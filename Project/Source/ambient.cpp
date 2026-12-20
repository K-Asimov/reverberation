#include <cmath>
#include <algorithm>
#include <vector>
#include <cstdio>
using namespace std;
constexpr int rate=32000, frameCount=rate*144;
struct Frame {float l,r;};
vector<Frame> bus(frameCount);
void voice(double start,double duration,int midi,double amp,double pan,int kind){
 const double w=2*M_PI*440*exp2((midi-69)/12.)/rate;
 const int offset=start*rate;
 for(int i=0;i<duration*rate;i++){
    double x=i*w,t=double(i)/rate,u=t/duration;
    double env=sin(M_PI*u);
    double left,right;
    if(kind==0){
        env=env*env;
        left=sin(x)+.4*sin(1.002*x)+.24*sin(2.001*x)+.08*sin(2.998*x);
        right=sin(x)+.4*sin(.998*x)+.24*sin(1.999*x)+.08*sin(3.002*x);
    }else if(kind==3){
        env=(1-exp(-t*130))*exp(-t*1.25)*(1-u);
        left=sin(x)+.48*sin(2.0004*x)+.18*sin(3.001*x)+.13*sin(5.005*x)*exp(-5*t);
        right=left;
    }else{
        env=(1-exp(-t*(kind==1?3:26)))*exp(-t*.52)*(1-u);
        left=sin(x)+.24*sin(2*x)+.085*sin((kind==1?3.0:4.013)*x)*exp(-t);
        right=sin(x*1.0007)+.22*sin(1.999*x)+.085*sin((kind==1?3.0:4.013)*x)*exp(-t);
    }
    auto &s=bus[(offset+i+frameCount)%frameCount];
    s.l+=amp*env*left*(1-pan);
    s.r+=amp*env*right*(1+pan);
 }
}
void render(bool night){
 fill(bus.begin(),bus.end(),Frame{});
 int dawn[][5]={{29,48,52,57,60},{33,48,52,59,64},{36,43,50,55,64},{31,47,50,57,62},{29,45,52,55,60},{28,47,50,55,62},{26,45,48,53,64},{31,43,50,55,60}};
 int ice[][5]={{35,42,50,57,61},{31,42,47,54,62},{38,45,52,54,61},{33,40,47,52,61},{35,42,49,54,62},{30,42,49,57,61},{31,43,50,54,59},{33,45,52,59,62}};
 int line[][8]={{69,76,74,67,72,71,69,62},{66,71,76,73,69,66,62,64}};
 int bars=night?24:16;
 double length=144./bars;
 for(int j=0;j<bars;j++){
   int *c=night?ice[j%8]:dawn[j%8];
   double t=j*length;
   for(int k=0;k<5;k++)
      voice(t-length*.67+.33*k,length*1.66,c[k],k==0?.15:.079,k==0?0:(k-2.5)*.26,0);
   voice(t+.5,10,line[night][j%8],.115,.15,night?2:1);
   if(night){
      if(j%3!=2)voice(t+2,8,c[4]+12,.055,-.4,2);
      voice(t+4.5,8,c[2]+(j<8?12:24),.037,.35,2);
   }else{
      voice(t+3.25,10,c[4]+12,.071,-.33,1);
      if(j%4!=3)voice(t+6,10,c[3]+(j<8?12:0),.086,.3,1);
   }
 }
}
void summer(int song){
 fill(bus.begin(),bus.end(),Frame{});
 // Diatonic chord voicings, bass followed by four upper parts.
 const int chord[][5]={{36,48,55,59,64},{33,48,52,55,60},{29,45,52,55,60},{31,47,50,55,62},{26,45,48,53,60},{28,43,50,55,59},{35,47,50,55,62},{33,45,52,59,64}};
 const int order[][8]={{2,0,3,7,2,5,4,3},{0,6,1,5,2,0,4,3},{2,5,1,3,2,3,0,0},{7,2,0,3,4,1,2,3},{0,5,2,3,1,5,4,3}};
 const int melody[][8]={{76,79,74,71,72,67,69,74},{67,71,72,67,69,64,65,62},{69,71,76,74,72,71,67,64},{71,69,67,62,65,64,60,62},{76,71,72,67,69,64,65,67}};
 const int transpose[]={5,2,-2,3,-5};
 const int bars[]={16,40,32,24,24};
 const int picking[]={1,2,4,3,2,4,2,3};
 int key=transpose[song];
 double bar=144./bars[song];
 for(int j=0;j<bars[song];j++){
    int slot=j%8;
    auto c=chord[order[song][slot]];
    double t=j*bar;
    int lead=melody[song][slot]+key;
    voice(t-bar*.65,bar*1.55,c[0]+key,.135,0,0);
    for(int k=1;k<5;k++)
       voice(t-bar*.55+.16*k,bar*1.42,c[k]+key,song==1?.036:.062,(k-2.5)*.23,0);
    switch(song){
    case 0:
       voice(t,11,lead,.108,.2,1);
       for(int k=1;k<=4;k++)voice(t+1.4*k,8,c[k]+key+12,.049,k%2?.4:-.4,2);
       break;
    case 1:
       voice(t,4,c[0]+key+12,.14,0,3);
       for(int k=1;k<8;k++)if(k!=5 || j%2)
          voice(t+bar*k/8,3,c[picking[k]]+key,.084,-.3,3);
       if(slot!=7)voice(t+bar*.25,5,lead,.096,.24,1);
       break;
    case 2:
       for(int k=0;k<3;k++){
          double beat=t+bar*(k==0?0:k==1?.375:.75);
          voice(beat,4,c[2+k]+key+12,.078,.24,3);
          voice(beat+.04,5,c[1+k]+key,.071,-.22,2);
       }
       if(j%2==0)voice(t+.35,7,lead,.118,0,1);
       break;
    case 3:
       voice(t-.7,9,lead,.13,-.14,0);
       voice(t+1,8,c[2]+key+12,.092,.31,1);
       if(slot%3)voice(t+4,7,c[4]+key+12,.069,-.26,2);
       break;
    default:
       voice(t,7,lead,.106,-.1,2);
       voice(t+1.5,6,c[3]+key+12,.079,.2,1);
       if(j%4!=3)voice(t+3.75,6,c[2]+key+12,.071,.12,2);
    }
    if(j>=8 && j<16)voice(t+bar*.65,5,c[4]+key+12,.043,-.28,1);
 }
}
void save(const char *name){
 for(int d:{1459,3011,5737,8017,12541,19079,25523,35171}){
   for(int i=0;i<frameCount;i++){
     auto src=bus[(i+frameCount-d)%frameCount];
     bus[i].l+=.21*src.r;
     bus[i].r+=.21*src.l;
   }
 }
 double power=0,peak=0;
 for(auto s:bus){power+=s.l*s.l+s.r*s.r;peak=max(peak,double(max(abs(s.l),abs(s.r))));}
 double gain=min(.85/peak,.135/sqrt(power/(2.*frameCount)));
 FILE* out=fopen(name,"wb");
 for(auto s:bus){short f[]={short(32767*s.l*gain),short(32767*s.r*gain)};fwrite(f,sizeof f,1,out);}
 fclose(out);
}
void panorama(int id){
 fill(bus.begin(),bus.end(),Frame{});
 const int chords[][5]={{38,45,52,54,61},{35,42,50,57,61},{31,43,50,54,59},{33,45,52,59,61},{28,47,50,54,62},{30,42,49,57,61},{36,43,50,55,59},{33,43,50,55,62}};
 const int progression[][8]={
    {0,2,1,3,4,2,7,0},{1,5,2,0,4,1,2,3},{4,1,2,6,4,5,1,7},{2,3,0,5,2,4,3,0},
    {0,3,1,2,4,5,2,7},{4,6,2,1,4,6,7,4},{1,0,2,3,1,4,2,5},{2,4,1,5,2,6,7,0}
 };
 const int motif[][8]={
    {76,78,73,71,66,69,67,66},{59,61,62,66,64,62,59,57},{71,73,74,79,78,73,71,69},{66,69,73,76,74,71,69,66},
    {69,76,78,74,71,69,67,62},{64,67,71,69,66,62,60,59},{73,76,74,71,69,66,62,61},{67,71,74,73,69,67,62,66}
 };
 const int shifts[]={1,-2,3,0,5,-3,2,-1};
 const int bars[]={16,24,24,16,32,16,24,16};
 int key=shifts[id];
 double b=144./bars[id];
 for(int j=0;j<bars[id];j++){
    int k=j%8;
    auto c=chords[progression[id][k]];
    double t=j*b;
    int m=motif[id][k]+key;
    for(int q=0;q<5;q++)
       voice(t-.7*b+.16*q,b*1.6,c[q]+key,q==0?.135:.064,q==0?0:(q-2.5)*.21,0);
    if(j>=8 && j<16)voice(t+b*.53,8,c[4]+key+12,.044,-.26,1);
    switch(id){
      case 0: // crystal harmonics
        voice(t,10,m,.084,.25,2);
        voice(t+3.6,8,c[2]+key+12,.059,-.25,1);
        if(k%2==0)voice(t+6,9,c[3]+key+24,.034,.38,2);
        break;
      case 1: // walking bass
        for(int n=0;n<4;n++)voice(t+n*b/4,4,c[1+n%2]+key,.088-n*.012,-.24,3);
        voice(t+1,8,m,.135,.2,1);
        break;
      case 2: // distant lights
        for(int n=0;n<3;n++)voice(t+n*1.5,6,c[4-n]+key+12,.059,(n-1)*.5,2);
        voice(t-1,9,m-12,.09,0,0);
        break;
      case 3:
        voice(t,12,m,.115,.16,0);
        voice(t+4,9,c[2]+key,.096,-.32,1);
        break;
      case 4:
        for(int n=0;n<4;n++)voice(t+n*b/4,3,c[1+n]+key,.076,-.2,3);
        voice(t+.55,6,m,.088,.26,1);
        break;
      case 5:
        voice(t,10,m,.12,-.18,1);
        voice(t+3,8,m-12,.074,.24,1);
        if(k%2)voice(t+6,6,c[2]+key+12,.032,.3,2);
        break;
      case 6:
        for(int n=0;n<6;n++)voice(t+n,5,c[1+n%4]+key+(n>2?12:0),.057,.4*sin(n),1);
        voice(t,8,m,.084,-.15,0);
        break;
      case 7:
        voice(t-2,14,m,.1,.22,0);
        voice(t+2,10,c[4]+key,.085,-.18,1);
        if(k%2==0)voice(t+6,8,c[2]+key+12,.052,.32,2);
    }
 }
}
int main(int argc,char **argv){
 if(argc==2){
    int id=0;
    for(auto name:{"frost.raw","caravan.raw","spire.raw","valley.raw","lagoon.raw","ruins.raw","halo.raw","citadel.raw"}){
        panorama(id++);save(name);
    }
    return 0;
 }
 render(false);save("orbit.raw");
 render(true);save("aurora.raw");
 int i=0;
 for(auto name:{"islands.raw","meadow.raw","coast.raw","harbor.raw","platform.raw"}){
    summer(i++);save(name);
 }
}
