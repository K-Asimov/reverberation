"""Render the Janhyang 4.0 scores to a separate directory. Python, NumPy, SciPy, FFmpeg."""
from pathlib import Path
from functools import lru_cache
from concurrent.futures import ProcessPoolExecutor
import sys, subprocess, re, shutil
import numpy as np
from scipy import signal

R = 32000
# tonic, seconds/bar, opening / bridge / resolution, picking grid,
# accompaniment / theme / answer, contour, room send, rhythmic character
scores = """
coastalcity 0 3.65 14253625 43621455 16423541 12034023 rhodes felt nylon 57865323 .19 brush
orbit -3 5.15 66411255 44226633 61445566 10003000 cloud glass cello 35685321 .43 drift
aurora 2 4.45 41625415 62413524 41643251 102030040000 strings bell felt 85325678 .38 drift
islands 3 3.45 15412645 43251455 14632541 123542 harp flute bell 35689865 .24 lilt
coast 4 3.38 15364125 42361425 16342451 12034032 nylon felt flute 53568985 .16 brush
harbor -2 3.55 12513645 64251345 14256351 103403 felt reed harp 38565321 .23 lilt
platform 1 4.23 63144125 21456345 64325151 10200400 felt felt cello 86532353 .29 hush
moontide -4 4.96 24651425 66344255 24516451 100302000400 rhodes glass reed 53216532 .37 drift
paradise 5 3.47 41564125 23513645 41652451 10302430 nylon mallet rhodes 68535653 .18 brush
frost 1 4.67 64152366 21364553 61425366 100040002000 harp glass strings 85312135 .44 hush
caravan -2 4.33 62643566 44152633 64216366 102013 oud cello reed 35653212 .29 pulse
spire -3 3.87 62514363 42513625 64152366 10300420 rhodes rhodes mallet 65323586 .25 brush
valley 3 4.14 45116245 31654255 46152541 102403 nylon flute strings 23585653 .33 lilt
lagoon -1 3.62 25162541 43215645 25143651 12043025 harp mallet flute 35653235 .21 lilt
ruins 0 5.10 22662453 64152366 24635222 100003002000 oud reed harp 23563212 .46 drift
halo 4 4.71 11446655 33442515 14654251 102004030000 cloud harp glass 56898532 .41 drift
citadel -1 4.32 64351425 42156345 14632451 12003402 strings felt reed 65356853 .36 pulse
firefly 2 4.05 16452451 63254155 16423251 102304 nylon reed felt 32135653 .24 hush
hearth -3 3.69 14362511 46251345 14563251 103204 felt bell strings 85356853 .27 lilt
skytrail 1 3.78 41536245 21453645 41652451 12304032 harp felt rhodes 56865323 .27 pulse
starshore -1 4.50 64152641 24631545 61425641 100304002000 harp felt glass 86535231 .42 drift
dragoncape 2 3.36 14532645 64124515 41362511 124032 harp flute strings 35896532 .31 lilt
mirrorfalls -2 4.38 46125165 23165425 42635141 100304020400 felt celesta harp 86532568 .42 drift
mossvale 5 3.71 16452541 43261425 61423451 103240 nylon reed felt 53235685 .23 lilt
skyport -3 3.28 41526345 64213455 15624151 12043024 strings horn harp 15385632 .33 pulse
pilgrim 4 4.08 62516425 41625345 24651451 10230400 harp cello flute 65323568 .35 hush
elderwood 0 5.32 64231656 26413523 61432566 100020004000 cloud celesta cello 36853213 .48 drift
cloudwall -1 3.93 15643245 43162515 46125341 12004302 felt horn strings 13568532 .36 pulse
whitebay 3 3.54 14253641 62513425 41625141 132042 harp reed glass 85323565 .27 lilt
runehill -4 3.82 64153625 24653145 64124511 10320430 oud flute horn 35682353 .31 pulse
"""
album = {a[0]:a[1:] for a in map(str.split,scores.strip().splitlines())}
def fade(x,a,r):
    return np.sin(1.570796*np.minimum(x/a,1))**2*np.sin(1.570796*np.minimum((x[-1]-x)/r,1))**2

@lru_cache(240)
def sample(kind,n,dur):
    t=np.arange(round(R*dur),dtype='f')/R
    p=t*(2*np.pi*440*2**((n-69)/12))
    sin,exp=np.sin,np.exp
    rng=np.random.default_rng(n*101+len(kind))
    if kind in ('nylon','harp','oud'):
        k={'nylon':1.45,'harp':.74,'oud':1.9}[kind]
        y=sum(g*sin(p*j*(1+j*j*.000018)+j*.2)*exp(-t*k*(1+.29*j))
              for j,g in enumerate([1,.49,.23,.09,.082,.042,.022,.013],1))
        return (y+.04*rng.normal(size=len(t)).astype('f')*exp(-t*87))*fade(t,.006,.32)
    if kind=='felt':
        y=.59*sin(p)+.41*sin(1.00165*p)+.36*sin(2.001*p)*exp(-t)+.136*sin(3.004*p)*exp(-2*t)+.062*sin(4.01*p)*exp(-4*t)
        return y*exp(-t*.94)*fade(t,.013,.45)
    if kind=='rhodes':
        return (sin(p+.48*sin(2*p)*exp(-3*t))+.24*sin(2*p)*exp(-t))*exp(-.84*t)*fade(t,.017,.44)
    if kind in ('glass','mallet','bell'):
        k={'glass':.54,'mallet':2.25,'bell':.98}[kind]
        return (sin(p)+.28*sin(2*p)*exp(-t)+.185*sin(p*(3.99 if kind=='mallet' else 2.756))*exp(-t*2)+.066*sin(5.41*p)*exp(-t*4))*exp(-t*k)*fade(t,.007 if k>1 else .024,.53)
    if kind=='celesta':
        # Paired metal bars with a short, bright attack and a softer beating fundamental.
        y=(sin(p)+.48*sin(1.002*p))*exp(-1.18*t)
        y+=.37*sin(3.97*p)*exp(-3.7*t)+.12*sin(9.16*p)*exp(-7*t)
        return .74*y*fade(t,.008,.36)
    z=p+.16*sin(30*t)*np.minimum(t*1.8,1)
    if kind=='horn':
        swell=fade(t,.36,.46)
        return .67*swell*(sin(z)+swell*(.43*sin(2*z)+.25*sin(3*z)+.10*sin(4*z)))
    if kind=='bass':
        return (sin(p)+.41*sin(2*p)+.12*sin(3*p))*exp(-.84*t)*fade(t,.043,.59)
    if kind in ('reed','flute','cello'):
        y=sin(z)+(.08 if kind=='flute' else .29)*sin(2*z)+.094*sin(3*z)
        if kind=='cello':
            y+=.17*sin(4*z)+.116*sin(5*z)+.061*sin(6*z)
        else:
            air=signal.sosfilt(signal.butter(2,[670,3200],fs=R,btype='bandpass',output='sos'),rng.normal(size=len(t)))
            y+=.068*air
        return y*fade(t,.27,.46)*.69
    return (.5*sin(z)+.27*sin(p*1.003)+.23*sin(p*.997)+.18*sin(2*p)+(.13 if kind=='strings' else .03)*sin(3*z))*fade(t,1.42,1.58)

def render(name):
    key,bar,A,B,C,pattern,back,lead,answer,theme,send,style=album[name]
    key,bar,send=int(key),float(bar),float(send)
    rng=np.random.default_rng(719+list(album).index(name))
    u=rng.uniform
    # Root, inner voices and colour tone in C major. Transpose as a unit.
    chords=[[36,48,55,59,64,67],[38,50,53,57,60,64],[40,47,52,55,59,62],
            [41,48,53,57,60,64],[31,50,55,57,62,67],[33,48,52,57,60,64]]
    sections=[A,A[:4]+B[4:],B,C[:4]+A[4:],B[:4]+C[4:],A,C]
    N=round(R*bar*56)
    mix=np.zeros((N,2),'f')
    def put(t,y,g,pan):
        i=round(t*R)%N
        k=min(len(y),N-i)
        for ch,vol in enumerate(np.sqrt([1-pan,1+pan])*g):
            mix[i:i+k,ch]+=y[:k]*float(vol)
            if k<len(y): mix[:len(y)-k,ch]+=y[k:]*float(vol)
    def note(t,kind,n,g,pan,dur=4):
        put(t+u(-.012,.012),sample(kind,n+key,dur),g*u(.89,1.08),pan)
    x=np.arange(R//2)/R
    tap=np.sin(2*np.pi*(67*x-1.9*np.exp(-30*x)))*np.exp(-12*x)*fade(x,.006,.08)
    for s,phrase in enumerate(sections):
        for j,root in enumerate(phrase):
            t=(8*s+j)*bar
            c=chords[int(root)-1]
            flow=[.84,1,.96,.69,1.06,.93,.78][s]*(1+.08*np.sin(j*.81))
            space=style=='drift'
            pad=back if back in ('strings','cloud') else 'cloud'
            if space or pad==back or s in (2,3,4,6) or j%4<2:
                for h in (1,2,3):
                    note(t-.92+h*.051,pad,c[h],(.033 if space or s==3 or pad==back else .017)*flow,.32*(h-2),bar+1.98)
            note(t,'bass',c[0]+(12 if c[0]+key<31 else 0),.081*flow,0,bar)
            if s in (1,2,4,5) and j%4!=3 and style in ('brush','pulse','lilt'):
                note(t+bar*.62,'bass',c[1],.036,.04,1.6)
                if style!='lilt':
                    put(t,tap,.035,0)
                    for h in (1,3,5,7):
                        noise=signal.lfilter([1,-.86],[1],rng.normal(size=len(x)))
                        put(t+h*bar/8+.028,noise*np.exp(-x*19)*fade(x,.024,.1),.005 if style=='brush' else .002,.38)
            for i,v in enumerate(map(int,pattern)):
                if not v or (j%4==3 and i/len(pattern)>.57) or (s==3 and i>1):continue
                if (s==6 or (s==0 and j<2)) and i%2:continue
                if s in (2,5) and i>0:v=6-v
                at=t+bar*i/len(pattern)+(.031 if i%2 and style=='brush' else 0)
                note(at,'rhodes' if pad==back else back,c[v],flow*(.051 if i==0 else .037),-.36)
                if s in (1,4) and i==0 and j%2==0:
                    for h in (2,3,4):note(t+.035*h,'felt' if back!='felt' else 'rhodes',c[h],.027,.4)
            # A recurring contour, voiced against each chord, with a lower interlude.
            if (s==3 and j%2) or (j==7 and s in (0,2,6)):continue
            contour=theme[::-1] if s in (2,4) else theme
            start=(j+[0,0,2,4,1,0,5][s])%8
            grid=[.06,.52,.77] if j%2==0 else [.21,.62,.84]
            if style=='lilt':grid=[.02,.36,.68]
            if style=='pulse':grid=[.13,.49,.74]
            count=1 if space or s==3 or j%4==3 else 2
            if s in (1,4,5) and j%2==0:count+=1
            for i in range(count):
                target=60+[0,2,4,5,7,9,11,12,14][int(contour[(start+i)%8])-1]
                choices=[n+d for n in c[1:] for d in (0,12,24) if 59<=n+d<=76]
                pitch=min(choices,key=lambda n:abs(n-target))
                if i and pitch==prev:pitch=min((n for n in choices if n!=prev),key=lambda n:abs(n-target))
                prev=pitch
                voice=answer if s==3 or (s in (2,4) and j%2==0) or (s==5 and i==2) else lead
                if voice in ('cello','horn') or s==3 and pitch>68:pitch-=12
                if voice=='bell' and pitch<66:pitch+=12
                length=min(2.9,bar*((grid[i+1] if i+1<count else 1)-grid[i])+.13) if voice in ('flute','reed','cello','horn') else bar+1 if voice in ('cloud','strings') else 4.8
                note(t+bar*grid[i],voice,pitch,flow*(.059 if i==0 else .044),.21,length)
            if s in (1,4,5) and j in (1,5):
                note(t+bar*.84,'harp',c[4]+12,.026,-.54)
    for delay,gain in [(.159,.083),(.31,.06),(bar/4,send*.32)]:
        mix+=np.roll(mix[:,::-1],round(delay*R),axis=0)*gain
    for ch in range(2):
        t=np.arange(4*R)/R
        ir=rng.normal(size=len(t))*fade(t,.045,.23)*np.exp(-(.86/send)*t)
        ir=signal.sosfilt(signal.butter(2,3400,fs=R,output='sos'),ir)
        wet=signal.oaconvolve(mix[:,ch],(ir/np.linalg.norm(ir)).astype('f'))
        wet[:len(ir)-1]+=wet[N:]
        mix[:,ch]+=send*wet[:N]
    # Low-level outdoor and cabin details, independent of the shared surf player.
    if name=='firefly':
        x=np.arange(round(.049*R))/R
        for t in np.arange(.3,N/R,2.7):
            f=u(3270,3850)
            pan=u(-.8,.8)
            for i in range(rng.integers(3,7)):
                put(t+.072*i,np.sin(6.283*x*(f+1330*x))*fade(x,.014,.022),u(.0006,.0017),pan)
    elif name=='hearth':
        x=np.arange(round(.15*R))/R
        for t in rng.uniform(0,N/R,680):
            crack=signal.lfilter([.28],[1,-.72],rng.normal(size=len(x)))
            put(t,crack*np.exp(-x*u(55,270))*fade(x,.001,.02),u(.002,.013),u(-.65,.65))
    elif name=='coastalcity':
        x=np.arange(round(.24*R))/R
        for t in (6,43,95,141,193):
            for i in range(3):
                put(t+i*.28,np.sin(6.283*x*(u(1650,2100)+1700*x))*fade(x,.06,.17),.0018,.54)
    raw=out/(name+'.f32')
    mix.tofile(raw)
    args=['ffmpeg','-hide_banner','-nostats','-f','f32le','-ar',str(R),'-ac','2','-i',str(raw)]
    log=subprocess.run(args+['-af','ebur128=peak=true:framelog=verbose','-f','null','-'],capture_output=True,check=True).stderr.decode().split('Summary:')[-1]
    loud,peak=[float(re.search(k+r'\s*(-?[0-9.]+)',log)[1]) for k in ['I:','Peak:']]
    gain=min(-20-loud,-1.6-peak)
    subprocess.run(args+['-v','error','-af',f'volume={gain}dB','-sample_fmt','s16p','-c:a','alac','-y',str(out/(name+'.m4a'))],check=True)
    raw.unlink()
    print(name,N/R,loud+gain,peak+gain,flush=True)

out=Path(sys.argv[1])
if __name__=='__main__':
    out.mkdir(exist_ok=True,parents=True)
    shutil.copyfile(Path(__file__).resolve().parents[1]/'MusicReview/Picnic.m4a',out/'meadow.m4a')
    with ProcessPoolExecutor(3) as pool:
        list(pool.map(render,sys.argv[2:] or album))
