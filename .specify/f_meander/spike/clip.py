import json,sys,subprocess
from pathlib import Path
from PIL import Image,ImageDraw
H=Path(__file__).parent; n=sys.argv[1]; F=json.load(open(H/f'clip_{n}.json'))
p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','gray','-s','640x360','-r','30','-i','-','-c:v','libx264','-crf','20','-pix_fmt','yuv420p',str(H/f'clip_{n}.mp4')],stdin=subprocess.PIPE)
for k,f in enumerate(F):
    m=Image.new('L',(64,36)); m.putdata(f['m']); im=m.resize((1280,720),Image.BILINEAR); d=ImageDraw.Draw(im)
    P=list(zip(f['x'],f['y'])); d.line(P+P[:2],fill=255,width=7,joint='curve'); im=im.resize((640,360),Image.LANCZOS)
    ImageDraw.Draw(im).text((8,6),n,fill=200,font_size=16); p.stdin.write(im.tobytes())
    if k==700: im.save(H/f'clip_{n}.png')
p.stdin.close(); p.wait()
