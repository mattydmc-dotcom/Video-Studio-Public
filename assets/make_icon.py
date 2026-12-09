# Generate a multi-resolution Windows ICO from the approved vector geometry.
import struct, math, zlib, sys
def png(n):
    def chunk(t,d):
        return struct.pack(">I",len(d))+t+d+struct.pack(">I",zlib.crc32(t+d)&0xffffffff)
    def sample(x,y):
        dx=max(10-x,0,x-30); dy=max(10-y,0,y-30)
        if dx*dx+dy*dy>100:return (0,0,0,0)
        if 9<=x<=21 and abs(y-20)<=10*(21-x)/12:return (219,118,135,255)
        for ax,ay,bx,by in [(23,10,33,20),(33,20,23,30)]:
            t=max(0,min(1,((x-ax)*(bx-ax)+(y-ay)*(by-ay))/200))
            if (x-ax-t*(bx-ax))**2+(y-ay-t*(by-ay))**2<=1.3**2:return (241,237,240,255)
        return (64,49,57,255)
    rows=[]
    for y in range(n):
        row=bytearray([0])
        for x in range(n):
            s=[sample((x+(i+.5)/4)*40/n,(y+(j+.5)/4)*40/n) for i in range(4) for j in range(4)]
            a=sum(p[3] for p in s)
            row.extend([round(sum(p[k]*p[3] for p in s)/a) if a else 0 for k in range(3)]+[round(a/16)])
        rows.append(row)
    return b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack(">IIBBBBB",n,n,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(rows)))+chunk(b'IEND',b'')
sizes=[16,24,32,48,64,128,256]
images=[png(n) for n in sizes]
offset=6+16*len(sizes)
with open(sys.argv[1],"wb") as f:
    f.write(struct.pack("<HHH",0,1,len(sizes)))
    for n,p in zip(sizes,images):
        f.write(struct.pack("<BBBBHHII",n%256,n%256,0,0,1,32,len(p),offset))
        offset+=len(p)
    for p in images:f.write(p)

with open(sys.argv[1]+".png","wb") as f: f.write(images[-1])
