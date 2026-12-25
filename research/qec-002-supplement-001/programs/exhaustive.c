/* QSN-001 review: visit EVERY subset of 90 qubits with at most W elements, and print those with zero boundary.
   No splitting, no symmetry, no pruning. Own coordinates: qubit = 45*j + 3x + y, check = 3x + y (unreflected).
   usage: exhaustive W PART PARTS   (parts divide the subsets by least element, only to use two cores) */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
static uint64_t col[90]; static int W, pick[16]; static uint64_t seen[16];
static int idx(int x,int y){return 3*(((x%15)+15)%15)+(((y%3)+3)%3);}
static void hit(int w){printf("%d",w);for(int i=0;i<w;i++)printf(" %d",pick[i]);puts("");}
static void go(int from,int w,uint64_t s){
  if(w+1==W){ seen[W]+=90-from; for(int q=from;q<90;q++) if((s^col[q])==0){pick[w]=q;hit(W);} return; }
  for(int q=from;q<90;q++){ pick[w]=q; uint64_t t=s^col[q]; seen[w+1]++; if(!t)hit(w+1); go(q+1,w+1,t);} }
int main(int c,char**v){
  W=atoi(v[1]); int part=atoi(v[2]),parts=atoi(v[3]); (void)c;
  /* d1(u0,u1) = B*u0 + A*u1, A = x^9+y+y^2, B = 1+x^10+x^11 */
  int A[3][2]={{9,0},{0,1},{0,2}},B[3][2]={{0,0},{10,0},{11,0}};
  for(int x=0;x<15;x++)for(int y=0;y<3;y++)for(int k=0;k<3;k++){
    col[idx(x,y)]^=1ULL<<idx(x+B[k][0],y+B[k][1]); col[45+idx(x,y)]^=1ULL<<idx(x+A[k][0],y+A[k][1]); }
  if(part==0){seen[0]=1;puts("0");}
  for(int q=0;q<90;q++) if(q%parts==part){ pick[0]=q; seen[1]++; if(!col[q])hit(1); go(q+1,1,col[q]); }
  for(int w=0;w<=W;w++) fprintf(stderr,"%d %llu\n",w,(unsigned long long)seen[w]);
}
