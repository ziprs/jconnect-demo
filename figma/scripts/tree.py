import json,sys
# usage: tree.py file.json nodeid [maxdepth]
d=json.load(open(sys.argv[1]))
nodes=d.get('nodes',{})
target=sys.argv[2]; md=int(sys.argv[3]) if len(sys.argv)>3 else 99
def find(n,i):
    if n.get('id')==i: return n
    for c in n.get('children',[]):
        r=find(c,i)
        if r: return r
root=None
for k,v in nodes.items():
    root=find(v['document'],target)
    if root: break
if root is None: print('notfound'); sys.exit()
def bb(n):
    b=n.get('absoluteBoundingBox') or {}
    return (round(b.get('x',0)),round(b.get('y',0)),round(b.get('width',0)),round(b.get('height',0)))
def p(n,dep,ox,oy):
    b=bb(n)
    extra=''
    if n['type']=='TEXT': extra=' "%s"'%n.get('characters','')[:40]
    fills=[f for f in n.get('fills',[]) if f.get('visible',True)]
    if fills:
        f=fills[0]
        if f['type']=='SOLID':
            c=f['color'];extra+=' fill#%02X%02X%02X'%(round(c['r']*255),round(c['g']*255),round(c['b']*255))+('' if f.get('opacity',1)==1 else ' op%.2f'%f['opacity'])
        else: extra+=' fill:'+f['type']
    if n.get('cornerRadius'): extra+=' r=%s'%n['cornerRadius']
    if n.get('rectangleCornerRadii'): extra+=' rr=%s'%n['rectangleCornerRadii']
    if n.get('isMask'): extra+=' MASK'
    if n.get('visible') is False: extra+=' HIDDEN'
    if n.get('clipsContent'): extra+=' clip'
    print('  '*dep+f"{n['type']} {n['id']} '{n.get('name')}' {b[0]-ox},{b[1]-oy} {b[2]}x{b[3]}{extra}")
    if dep<md:
        for c in n.get('children',[]): p(c,dep+1,ox,oy)
b=bb(root)
p(root,0,b[0],b[1])
