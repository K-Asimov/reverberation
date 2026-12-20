#include <cmath>
#include <cstdio>
#include <vector>
#include <random>
using namespace std;
constexpr int sr=32000, beat=30000, n=128*beat;
struct Frame{float l,r;};
vector<Frame> mix(n);
mt19937 gen(111);
double rand1(){return uniform_real_distribution<double>(-1,1)(gen);}
void note(double start,int key,double gain,double pan, double hold){
 double f=440*exp2((key-69)/12.),w=2*M_PI*f/sr;
 int pos=round(start*beat)+n;
 for(int i=0;i<sr*(hold+4);i++){
   double t=double(i)/sr,p=w*i;
   double env=(1-exp(-t*68))*exp(-t*(.48+f*.00055)-max(t-hold,0.)*2.5);
   double tone=.64*sin(p+.31*exp(-3*t)*sin(2*p))+.36*sin(p*1.0016)+.16*sin(p*2.002)*exp(-1.8*t)+.07*sin(3.008*p)*exp(-3*t);
   double a=gain*tone*env;
   auto &s=mix[(pos+i)%n]; s.l+=a*(1-pan);s.r+=a*(1+pan);
 }
}
int main(){
 int chords[][5]={{38,54,57,61,64},{37,52,56,59,64},{35,50,54,57,61},{33,49,52,59,64},{31,47,54,57,62},{30,49,52,57,61},{28,47,50,54,57},{33,50,52,55,59}};
 int tune[][8]={{76,78,81,0,80,76,71,0},{73,74,78,0,76,73,71,69},{71,74,81,78,0,76,73,0},{69,71,74,0,73,71,69,0}};
 for(int b=0;b<32;b++){
   auto c=chords[b%8];double t=b*4;
   note(t,c[0],.155,0,3.7);
   for(int k=1;k<=4;k++)note(t+.06*k+.018*rand1(),c[k],.072+.009*rand1(),(k-2.5)*.16,3.3);
   if(b%3!=1)note(t+2.52,c[2+b%3],.052,-.22,1.4);
   double offset[]={.85,1.52,2.05,3.5,4.08,5.53,6.1,7.52};
   if(b%2==0)for(int k=0;k<8;k++){
     int key=tune[(b/2+b/8)%4][k];
     if(key && (b%8!=6 || k<3) && (b>=8 || k%2==0))note(t+offset[k],key-(b>=16&&b<24?12:0),.067+.013*rand1(),.13,1.65);
   }
 }
 for(int d:{2333,3863,6311,9719,14503,22717}){
   for(int i=0;i<n;i++){auto a=mix[(i+n-d)%n]; mix[i].l+=a.r*.155;mix[i].r+=a.l*.155;}
 }
 auto save=[](const char* path){
   double peak=0;for(auto s:mix)peak=max(peak,double(max(abs(s.l),abs(s.r))));
   FILE *file=fopen(path,"wb");
   for(auto s:mix){short lr[]={short(s.l*27800/peak),short(s.r*27800/peak)};fwrite(lr,2,2,file);} fclose(file);
 };
 save("keys.raw");
 for(int ch=0;ch<2;ch++){
   double low=0,mid=0,air=0;
   for(int i=0;i<n;i++){
     double t=2*M_PI*i/n,x=rand1();
     low+=.014*(x-low);mid+=.092*(x-mid);air+=.48*(x-air);
     double surge=pow(.5+.5*sin(17*t+1.4*sin(3*t)+.8*sin(7*t)+.16*ch),2);
     double wash=.2+surge*(.65+.15*cos(5*t))+.06*sin(32*t);
     double v=(low*2.3+mid*.48+air*.15*wash)*wash*min(1.,min(i,n-i)/6400.);
     (ch?mix[i].r:mix[i].l)=v;
   }
 }
 save("surf.raw");
}
