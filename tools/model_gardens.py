"""Blender 4.3: original meshes, origin at soil, front toward +Z."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from craft_mesh import *

iron='393833'
wood=['9d5930','b77744','ad673b','c18852']
def box(x,y,z,a,b,c,color,band=0):
    plank(V((x,y,z)),X*a,Y*b,Z*c,color,band)

def oval(p,size,tone,band=3,n=14):
    c=V(p)
    grid([[c+V((size[0]*cos(t)*cos(a),size[1]*sin(t),size[2]*cos(t)*sin(a)))
           for a in [i*tau/n for i in range(n+1)]]
          for t in [pi*(j/10-.5) for j in range(11)]],tone,band)

def ring(p,a,b,r,tone,band=1):
    tube([V(p)+a*cos(i*tau/32)+b*sin(i*tau/32) for i in range(33)],r,tone,band)

# Bread oven. Sandstone courses, recessed arched mouth and split log crib.
stone=['c5a48c','b19985','988071','a5876b']
for side in [-1,1]:
    for j in range(6):
        for k in range(3):
            box(side*.86,j*.18-.08,(k-1)*.53,.36,.175,.525,rng.choice(stone),3)
box(0,.87,0,2.28,.195,1.86,'a39a88',3)
for j in range(4):
    for i in range(7-j):
        p=V(((i-3+j*.5)*.185,.13+j*.166,.61+rng.random()*.12))
        tube([p-Z*1.15,p],.092,rng.choice(wood),0,9)
        oval(p,(.088,.088,.009),'e5b576',0,8)
        tube([p+Z*.01,p+Z*.01+X*.055-Y*.04],.004,iron)
oval((0,.99,-.08),(1.01,.95,.76),'d6975c',3,30)
box(0,1.15,.607,1.16,.37,.37,iron,3)
oval((0,1.31,.793),(.579,.46,.022),'321b12')
for i in range(17):
    t=pi*i/16
    a=X*cos(t)+Y*sin(t)
    plank(V((0,1.3,.7))+a*.625,a*.225,(-X*sin(t)+Y*cos(t))*.112,Z*.39,rng.choice(['b45836','a9472c','d27644']),3)
for s in [-1,1]:
    for j in range(2):
        box(s*.63,1.05+j*.169,.71,.23,.16,.39,'b45a39',3)
box(0,1.015,.823,1.15,.055,.35,'665045',3)
for j in range(6):
    box(0,1.81+.11*j,-.18,.44,.106,.435,rng.choice(stone),3)
box(0,2.48,-.18,.58,.08,.55,iron,1)
for s in [-1,1]:box(s*.185,2.395,-.18,.025,.13,.36,iron,1)
for x in [-.38,.38]:
    for i in range(4):
        oval((x+.055*sin(i*2),1.1,.838),(.056,.067+i*.031,.049),'ff892c',3,8)
save('Backofen')

oval((0,0,0),(.34,.044,.235),'e6a24c')
oval((0,.026,0),(.309,.035,.21),'ffcf73')
for i in range(9):
    oval((.23*cos(i*2.4),.059,.14*sin(i*2.4)),(.048,.012,.047),'c03b25',3,8)
save('Pizza')

# Plank table with crossed end trestles and ceramic dishes.
for z in [-.58,0,.58]:
    for j in range(4 if not z else 2):
        box(0,.78 if not z else .44,z+j*.16-(.24 if not z else .08),1.95,.058,.154,rng.choice(wood))
for x in [-.7,.7]:
    for s in [-1,1]:
        plank(V((x,.34,0)),X*.093,Y*.82+Z*s*1.04,Z*.115,wood[0])
        oval((x+.05,.37,s*.15),(.023,.021,.021),iron,1,8)
    box(x,.38,0,.106,.086,1.55,wood[2])
for x in (-.57,.57):
    oval((x,.824,0),(.176,.019,.176),'e9e1cb')
    ring((x,.841,0),X*.148,Z*.148,.007,'538289')
for i in range(6):
    p=V((0,1,0))
    tip=p+V((.105*cos(i*2.4),.15+rng.random()*.1,.09*sin(i*2.4)))
    tube([p,tip],.005,'728348')
    oval(tip,(.045,.04,.045),'e78663',3,8)
oval((0,.94,0),(.097,.147,.097),'608d84')
save('Sitzplatz')

# Cedar plunge tub with exterior hoops, coping and brass ladder.
for i in range(44):
    a=tau*i/44
    radial=X*cos(a)+Z*sin(a)
    tangent=-X*sin(a)+Z*cos(a)
    plank(radial*1.44+Y*.33,tangent*.202,Y*1.18,radial*.103,rng.choice(wood))
    plank(radial*1.43+Y*.924,tangent*.206,Y*.081,radial*.211,'daa674')
for y in (.23,.73):
    ring((0,y,0),X*1.497,Z*1.497,.022,'625851')
for x in (-.34,.34):
    tube([V((x,.12,1.74))]+[V((x,1.03+.24*sin(i*pi/12),1.5+.24*cos(i*pi/12))) for i in range(13)]+[V((x,.48,1.26))],.035,'aea88d')
for j in range(3):
    box(0,.25+j*.26,1.74,.74,.055,.22,wood[2])
save('Badefass')
for x in (-.33,.33):
    plank(V((x,.27,.04)),X*.057,Y*.54+Z*1.34,Z*.08,wood[2])
    plank(V((x,.27,-.1)),X*.062,Y*.54-Z*1.3,Z*.08,wood[0])
    oval((x,.29,0),(.046,.044,.042),iron,1)
for j in range(13):
    x=(j-6)*.048
    fabric='ebe2c2' if j%4<2 else '49887e'
    plank(V((x,.432,.34)),X*.049,Y*.032,Z*1.13,fabric,3)
    plank(V((x,.69,-.56)),X*.049,Y*.56-Z*.72,Z*.034,fabric,3)
oval((0,.86,-.73),(.32,.11,.105),'eee3c4')
save('Liege')

# Timber shelter and mesh run, with a low feeding rail.
for x in (-1.27,1.27):
    for z in (-1.04,1.04):
        box(x,.38,z,.083,1.05,.083,wood[1])
for j in range(14):
    box((j-6.5)*.158,1.03,-.89,.154,1.15,.08,rng.choice(wood))
    if j<6:box((j-6.5)*.158,1.02,-.14,.154,1.12,.08,rng.choice(wood))
box(0,.45,-.5,2.23,.09,.86,wood[1])
for s in (-1,1):
    box(s*1.04,1,-.53,.085,1.22,.84,wood[0])
    plank(V((s*.615,1.81,-.5)),X*1.32-Y*(s*.46),Y*.064,Z*1.11,'465b5c',1)
    for j in range(6):
        plank(V((s*.615,1.85,-1+j*.2)),X*1.32-Y*(s*.46),Y*.045,Z*.026,'617576',1)
    for j in range(18):
        tube([V((1.27*s,.02,-1+j*.116)),V((1.27*s,.77,-1+j*.116))],.007,iron,1,5)
    for h in (.07,.78):box(s*1.27,h,0,.052,.055,2.08,wood[1])
for j in range(25):
    box((j-12)*.103,.34,1.04,.033,.65,.04,wood[3])
for h in (.085,.653):box(0,h,1.04,2.56,.063,.065,wood[1])
plank(V((.6,.27,.29)),X*.48,Y*.035,Z*.89-Y*.407,wood[2])
for j in range(7):box(.6,.49-j*.057,-.14+j*.123,.49,.03,.026,wood[3])
box(0,.19,.76,.68,.13,.28,'8b5637')
save('Auslauf')
for c,name in [('c68552','Lotti'),('ece1ce','Flöckli')]:
    oval((0,.185,0),(.185,.196,.263),c)
    oval((0,.285,.203),(.145,.136,.145),c)
    oval((0,.205,-.253),(.079,.079,.075),'f2ebdc')
    for s in (-1,1):
        oval((s*.075,.486,.19),(.048,.164,.042),c)
        oval((s*.075,.49,.226),(.026,.114,.014),'e9aba4')
        oval((s*.096,.311,.299),(.023,.025,.018),'261d1b',1,10)
        oval((s*.097,.047,.173),(.056,.043,.105),'f4e1c1')
    oval((0,.262,.345),(.022,.017,.016),'bd7163')
    save(name)

# Enamel watering can. Rolled rims, bowed iron handle, brass rose.
for h,r in [(.015,.152),(.315,.146)]:
    ring((0,h,0),X*r,Z*r,.012,'b8a46c')
tube([Y*.018,Y*.31],.146,'378582',1,28)
oval((0,.30,0),(.145,.02,.144),'193c40',1)
tube([V((0,.292+.207*sin(t*pi/24),.134*cos(t*pi/24))) for t in range(25)],.017,'4f9a89')
tube([V((-.127-.176*sin(t*pi/24),.167+.116*cos(t*pi/24),0)) for t in range(25)],.016,'589684')
tube([V((.11,.061,0)),V((.245,.14,0)),V((.463,.382,0))],.033,'457973')
oval((.465,.393,0),(.055,.048,.072),'d8ad5b',1)
save('Giesskanne')
