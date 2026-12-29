#!/usr/bin/env python3
"""Deterministic opaque RGB CryptoWave artwork; standard library only."""
import argparse
import json
import math
from pathlib import Path
import struct
import zlib

SIZE = 1024
SIGNATURE = b"\x89PNG\r\n\x1a\n"

def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)

def encode_rgb(pixels):
    raw = b"".join(b"\0" + pixels[y*SIZE*3:(y+1)*SIZE*3] for y in range(SIZE))
    return SIGNATURE + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE,SIZE,8,2,0,0,0)) + chunk(b"IDAT",zlib.compress(raw,9)) + chunk(b"IEND",b"")

def decode_rgb(png):
    if not png.startswith(SIGNATURE):
        raise ValueError("bad PNG signature")
    p, body, header, ended = 8, [], None, False
    while p+12 <= len(png):
        n = struct.unpack_from(">I",png,p)[0]
        kind, data = png[p+4:p+8],png[p+8:p+8+n]
        end = p+12+n
        if end > len(png) or zlib.crc32(kind+data)&0xffffffff != struct.unpack_from(">I",png,p+8+n)[0]:
            raise ValueError("invalid PNG chunk")
        if kind == b"IHDR": header=struct.unpack(">IIBBBBB",data)
        if kind == b"IDAT": body.append(data)
        p=end
        if kind == b"IEND":
            ended=True
            break
    if header != (SIZE,SIZE,8,2,0,0,0) or not ended or p != len(png):
        raise ValueError("expected exact opaque noninterlaced 1024 RGB PNG")
    raw=zlib.decompress(b"".join(body))
    stride=SIZE*3+1
    if len(raw)!=stride*SIZE or any(raw[y*stride]!=0 for y in range(SIZE)):
        raise ValueError("unexpected pixel payload")
    return b"".join(raw[y*stride+1:(y+1)*stride] for y in range(SIZE))

def validate(png):
    pixels=decode_rgb(png)
    count=SIZE*SIZE
    bright=sum(1 for i in range(0,len(pixels),3) if min(pixels[i:i+3])>=205)
    dark=sum(1 for i in range(0,len(pixels),3) if max(pixels[i:i+3])<32)
    # Require a visibly broad light wave, and reject plain/blank backgrounds.
    central_bright=sum(1 for y in range(280,744) for x in range(140,884)
        if min(pixels[(y*SIZE+x)*3:(y*SIZE+x)*3+3])>=205)
    quadrants=[]
    for y0,x0 in ((0,0),(0,512),(512,0),(512,512)):
        quadrants.append(sum(1 for y in range(y0,y0+512,4) for x in range(x0,x0+512,4)
            if max(pixels[(y*SIZE+x)*3:(y*SIZE+x)*3+3])>=85))
    if not count*.025 <= bright <= count*.25 or central_bright < count*.02 or dark > count*.03 or min(quadrants)<9000:
        raise ValueError("icon is blank, dark, or missing a substantial high-contrast mark")
    return {"bright_pixels":bright,"dark_pixels":dark,"central_bright_pixels":central_bright}

def render():
    # Bright blue/teal field, not black even at the corners.
    pixels=bytearray(SIZE*SIZE*3)
    for y in range(SIZE):
        for x in range(SIZE):
            t=(x+y)/(2*(SIZE-1))
            glow=max(0,1-math.hypot(x-420,y-380)/750)
            i=(y*SIZE+x)*3
            pixels[i:i+3]=bytes((int(26+18*glow-9*t),int(71+42*t+16*glow),int(146-11*t+14*glow)))

    def blend(x,y,rgb,a):
        if a<=0:return
        i=(y*SIZE+x)*3
        if a>=1:pixels[i:i+3]=bytes(rgb)
        else:
            for k in range(3):pixels[i+k]=round(pixels[i+k]*(1-a)+rgb[k]*a)

    def ring(cx,cy,r,width,rgb,opacity=1):
        bound=r+width/2+1
        for y in range(max(0,int(cy-bound)),min(SIZE,int(cy+bound)+1)):
            for x in range(max(0,int(cx-bound)),min(SIZE,int(cx+bound)+1)):
                d=abs(math.hypot(x+.5-cx,y+.5-cy)-r)
                a=max(0,min(1,width/2+.5-d))*opacity
                blend(x,y,rgb,a)

    def segment(a,b,width,rgb,opacity=1):
        ax,ay=a;bx,by=b;dx,dy=bx-ax,by-ay
        l2=dx*dx+dy*dy
        r=width/2
        for y in range(max(0,int(min(ay,by)-r-1)),min(SIZE,int(max(ay,by)+r+2))):
            for x in range(max(0,int(min(ax,bx)-r-1)),min(SIZE,int(max(ax,bx)+r+2))):
                t=max(0,min(1,((x+.5-ax)*dx+(y+.5-ay)*dy)/l2)) if l2 else 0
                d=math.hypot(x+.5-(ax+t*dx),y+.5-(ay+t*dy))
                blend(x,y,rgb,max(0,min(1,r+.5-d))*opacity)

    def stroke(points,width,rgb):
        for a,b in zip(points,points[1:]):segment(a,b,width,rgb)

    ring(512,512,380,8,(117,229,239),.42)
    ring(512,512,314,17,(126,255,232),.75)
    ring(512,512,238,4,(146,243,255),.28)
    # Smooth original wave; piecewise sample cubic curves with a fixed seedless grid.
    curves=[((190,551),(260,551),(290,402),(365,402)),
            ((365,402),(442,402),(452,597),(515,597)),
            ((515,597),(584,597),(610,372),(681,372)),
            ((681,372),(749,372),(773,482),(835,425))]
    points=[]
    for p0,p1,p2,p3 in curves:
        for j in range(25):
            t=j/24;u=1-t
            points.append(tuple(u**3*p0[i]+3*u*u*t*p1[i]+3*u*t*t*p2[i]+t**3*p3[i] for i in (0,1)))
    stroke(points,100,(16,111,144))
    stroke(points,78,(41,230,233))
    stroke(points,49,(248,255,255))
    segment((835,425),(835,425),63,(248,255,255))
    # A distinct mint radar dot.
    segment((512,198),(512,198),38,(170,255,231))
    return encode_rgb(bytes(pixels))

def generate(root):
    png=render()
    result=validate(png)
    assets=root/"CryptoWave"/"Assets.xcassets"
    icon=assets/"AppIcon.appiconset"
    mark=assets/"BrandMark.imageset"
    for f in (icon,mark):f.mkdir(parents=True,exist_ok=True)
    info={"author":"xcode","version":1}
    (assets/"Contents.json").write_text(json.dumps({"info":info})+"\n")
    (icon/"Icon.png").write_bytes(png)
    (mark/"BrandMark.png").write_bytes(png)
    (icon/"Contents.json").write_text(json.dumps({"images":[{"filename":"Icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":info})+"\n")
    (mark/"Contents.json").write_text(json.dumps({"images":[{"filename":"BrandMark.png","idiom":"universal"}],"info":info})+"\n")
    # Check bytes on disk, not just the in-memory image.
    assert (icon/"Icon.png").read_bytes()==(mark/"BrandMark.png").read_bytes()
    return validate((icon/"Icon.png").read_bytes())

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--root",type=Path,default=Path.cwd())
    parser.add_argument("--self-test",action="store_true")
    args=parser.parse_args()
    if args.self_test:
        reference=render()
        assert reference==render(), "render is not reproducible"
        validate(reference)
        invalid=[encode_rgb(bytes(color)*(SIZE*SIZE)) for color in ((0,0,0),(255,255,255),(20,90,150))]
        invalid.append(reference[:-12])
        for png in invalid:
            try:
                validate(png)
            except (ValueError,zlib.error):
                pass
            else:
                raise AssertionError("invalid icon accepted")
        print("Self-test passed: reproducible rendering; black, white, flat blue and truncated PNG rejected")
    print("Generated and pixel-validated CryptoWave icon:",generate(args.root))
