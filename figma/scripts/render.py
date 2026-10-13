"""Render node ids to PNG files. usage: render.py scale outdir id=name id=name ...  (batched; caches url json)"""
import sys,os,json,time,urllib.request,urllib.error,hashlib,urllib.parse
scale=sys.argv[1]; out=sys.argv[2]; pairs=[a.split('=',1) for a in sys.argv[3:]]
os.makedirs(out,exist_ok=True)
tok=open(os.path.expanduser('~/.figma_token')).read().strip()
KEY='<FIGMA_FILE_KEY>'
here=os.path.dirname(os.path.abspath(__file__)); cdir=os.path.join(here,'..','cache')
todo=[(i,n) for i,n in pairs if not os.path.exists(os.path.join(out,n))]
for k in range(0,len(todo),60):
    chunk=todo[k:k+60]; ids=','.join(i for i,_ in chunk)
    h=hashlib.md5((ids+scale).encode()).hexdigest()[:10]; cf=os.path.join(cdir,f'render_{h}.json')
    if os.path.exists(cf): res=json.load(open(cf))
    else:
        url=f'https://api.figma.com/v1/images/{KEY}?ids={urllib.parse.quote(ids)}&scale={scale}&format=png'
        for attempt in range(4):
            try:
                res=json.loads(urllib.request.urlopen(urllib.request.Request(url,headers={'X-Figma-Token':tok}),timeout=600).read()); break
            except urllib.error.HTTPError as e:
                print('HTTP',e.code,e.read()[:200])
                if e.code==429 and attempt<3: time.sleep(60); continue
                raise
        json.dump(res,open(cf,'w'))
    for i,n in chunk:
        u=res['images'].get(i)
        if not u: print('NO IMAGE',i,n); continue
        open(os.path.join(out,n),'wb').write(urllib.request.urlopen(u,timeout=300).read()); print('saved',n)
