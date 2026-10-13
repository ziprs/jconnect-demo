"""Cached Figma REST GET. usage: fget.py <path?query> <cachefile>"""
import sys,os,json,time,urllib.request,urllib.error
path,cache=sys.argv[1],sys.argv[2]
if os.path.exists(cache) and os.path.getsize(cache)>0:
    print('cached',cache); sys.exit()
tok=open(os.path.expanduser('~/.figma_token')).read().strip()
url='https://api.figma.com/v1/'+path
for attempt in range(4):
    try:
        req=urllib.request.Request(url,headers={'X-Figma-Token':tok})
        data=urllib.request.urlopen(req,timeout=300).read()
        json.loads(data)
        open(cache,'wb').write(data); print('ok',cache,len(data)); break
    except urllib.error.HTTPError as e:
        print('HTTP',e.code, e.read()[:200])
        if e.code==429 and attempt<3: time.sleep(60); continue
        sys.exit(1)
