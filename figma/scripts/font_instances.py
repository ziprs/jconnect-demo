"""Generate static Plus Jakarta Sans TTFs from the variable font (OFL permits modification; names keep family)."""
import os
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','fonts')
for w,n in [(400,'Regular'),(500,'Medium'),(600,'SemiBold'),(700,'Bold'),(800,'ExtraBold')]:
    f=TTFont(os.path.join(D,'PlusJakartaSans[wght].ttf'))
    s=instantiateVariableFont(f,{'wght':w},updateFontNames=True)
    s['OS/2'].usWeightClass=w
    s.save(os.path.join(D,f'PlusJakartaSans-{n}.ttf')); print(n)
