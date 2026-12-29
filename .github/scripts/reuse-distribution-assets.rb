#!/usr/bin/env ruby
# Reuse a dedicated RSA signing key; never revoke or replace unrelated Apple assets.
require 'openssl'
require 'base64'
require 'json'
require 'net/http'
require 'uri'
require 'fileutils'

def b64url(value)
  Base64.urlsafe_encode64(value, padding: false)
end

def token
  header = b64url(JSON.generate(alg: 'ES256', kid: ENV.fetch('ASC_KEY_ID'), typ: 'JWT'))
  now = Time.now.to_i
  claims = b64url(JSON.generate(iss: ENV.fetch('ASC_ISSUER_ID'), iat: now, exp: now + 600, aud: 'appstoreconnect-v1'))
  input = "#{header}.#{claims}"
  key = OpenSSL::PKey.read(ENV.fetch('ASC_PRIVATE_KEY'))
  der = key.sign('SHA256', input)
  raw = OpenSSL::ASN1.decode(der).value.map { |n| [n.value.to_i.to_s(16).rjust(64, '0')].pack('H*') }.join
  "#{input}.#{b64url(raw)}"
end

def api(path)
  url = URI(path.start_with?('https://') ? path : "https://api.appstoreconnect.apple.com/v1/#{path}")
  abort 'Unexpected Apple API URL' unless url.scheme == 'https' && url.host == 'api.appstoreconnect.apple.com' && url.path.start_with?('/v1/')
  req = Net::HTTP::Get.new(url)
  req['Authorization'] = "Bearer #{token}"
  req['Content-Type'] = 'application/json'
  response = Net::HTTP.start(url.host, url.port, use_ssl: true, open_timeout: 15, read_timeout: 45) { |http| http.request(req) }
  unless response.is_a?(Net::HTTPSuccess)
    errors = JSON.parse(response.body).fetch('errors', []).map { |e| "#{e['code']}: #{e['title']}" } rescue []
    abort "Apple API GET #{url.path} returned #{response.code} #{errors.join('; ')}. No existing certificates or profiles were revoked."
  end
  JSON.parse(response.body)
end

def collection(path, filters = {})
  query = URI.encode_www_form(filters.merge('limit' => '100'))
  next_path = "#{path}?#{query}"
  items = []
  while next_path
    data = api(next_path)
    items.concat(data.fetch('data'))
    next_path = data.dig('links','next')
  end
  items
end

bundle = ENV.fetch('APPLE_BUNDLE_ID')
dir = File.join(ENV.fetch('RUNNER_TEMP'), 'cryptowave-signing')
FileUtils.mkdir_p(dir, mode: 0700)
File.umask(0077)
key = OpenSSL::PKey.read(ENV.fetch('APPLE_DISTRIBUTION_PRIVATE_KEY'))
abort 'Use a dedicated private RSA signing key of at least 2048 bits' unless key.is_a?(OpenSSL::PKey::RSA) && key.private? && key.n.num_bits >= 2048

ids = collection('bundleIds', 'filter[identifier]' => bundle)
# Apple may return UNIVERSAL for an explicit App ID that supports iOS.
# Never fall back to an unrelated identifier or a macOS-only App ID.
exact_ids = ids.select { |r| r.dig('attributes','identifier') == bundle }
if exact_ids.empty?
  abort 'Apple API returned no exact matching bundle ID. Verify APPLE_BUNDLE_ID is registered in the team associated with the ASC API key.'
end
eligible_ids = exact_ids.select { |r| %w[IOS UNIVERSAL].include?(r.dig('attributes','platform')) }
if eligible_ids.empty?
  platforms = exact_ids.map { |r| r.dig('attributes','platform') || 'unknown' }.uniq.join(', ')
  abort "Exact bundle ID found, but not eligible for iOS; Apple platform: #{platforms}."
end
abort 'Multiple eligible bundle IDs found; refusing to choose an ambiguous App ID.' unless eligible_ids.length == 1
app_id = eligible_ids.first
puts "Verified exact registered bundle ID (Apple platform: #{app_id.dig('attributes','platform')})."

cert = collection('certificates','filter[certificateType]' => 'DISTRIBUTION,IOS_DISTRIBUTION').find do |c|
  begin
    x509 = OpenSSL::X509::Certificate.new(Base64.decode64(c.fetch('attributes').fetch('certificateContent')))
    x509.not_after > Time.now + 86400 && x509.public_key.to_der == key.public_key.to_der
  rescue OpenSSL::OpenSSLError, KeyError
    false
  end
end
abort 'No matching existing Apple Distribution certificate' unless cert
puts 'Reusing matching Apple Distribution certificate.'
x509 = OpenSSL::X509::Certificate.new(Base64.decode64(cert.fetch('attributes').fetch('certificateContent')))
abort 'Distribution certificate does not match signing key' unless x509.check_private_key(key)
File.write(File.join(dir,'distribution.pem'), x509.to_pem)
File.write(File.join(dir,'distribution-key.pem'), key.to_pem)

profile_name = "CryptoWave CI App Store #{cert.fetch('id')}"
profile = collection('profiles', 'filter[name]' => profile_name, 'filter[profileType]' => 'IOS_APP_STORE').find do |p|
  a = p.fetch('attributes')
  a['name'] == profile_name && a['profileState'] == 'ACTIVE'
end
abort 'No matching existing active App Store provisioning profile' unless profile
puts 'Reusing active App Store provisioning profile.'
File.binwrite(File.join(dir,'distribution.mobileprovision'),Base64.strict_decode64(profile.fetch('attributes').fetch('profileContent')))
puts 'Distribution assets prepared; private files remain on the ephemeral runner.'
