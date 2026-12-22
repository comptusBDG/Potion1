/* THE A1200 - terminal natywny (Faza 1b). Eksportuje przez uaenative:
   t_open  : uruchamia /bin/sh pod PTY jako root (po wyjsciu z chroota w procesie
             potomnym; master PTY wraca do amiberry przez SCM_RIGHTS, wiec root
             amiberry NIE jest ruszany). Zwraca 0 / <0 blad.
   t_write : A1=bufor Amigi, D1=len -> pisze do PTY. Zwraca liczbe bajtow.
   t_read  : A1=bufor Amigi, D1=max -> czyta z PTY (nieblokujaco). >0 licznik,
             0 brak danych, -1 EOF (powloka wyszla).
   t_close : zamyka PTY. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <string.h>
#include <errno.h>
#include <sys/socket.h>
#include <sys/ioctl.h>
#include <termios.h>

struct uni { int32_t d1,d2,d3,d4,d5,d6,d7,a1,a2,a3,a4,a5,a7; };
typedef void* (*uni_resolve_t)(uint32_t);
uni_resolve_t uni_resolve = 0;              /* latane przez uaenative przy ladowaniu */

static int g_master = -1;

static int escape_chroot(void){
  if(chdir("/")!=0) return -10;
  const char*cand[]={"/usr","/etc","/lib","/tmp","/run",0};
  const char*t=0; for(int i=0;cand[i];i++) if(access(cand[i],F_OK)==0){t=cand[i];break;}
  if(!t) return -11;
  if(chroot(t)!=0) return -2;
  for(int i=0;i<256;i++) if(chdir("..")!=0) break;
  if(chroot(".")!=0) return -3;
  return 0;
}
static int send_fd(int sock,int fd){
  struct msghdr msg; memset(&msg,0,sizeof msg);
  char iobuf[1]={'F'}; struct iovec io={iobuf,1};
  char cbuf[CMSG_SPACE(sizeof(int))]; memset(cbuf,0,sizeof cbuf);
  msg.msg_iov=&io; msg.msg_iovlen=1; msg.msg_control=cbuf; msg.msg_controllen=sizeof cbuf;
  struct cmsghdr*c=CMSG_FIRSTHDR(&msg);
  c->cmsg_level=SOL_SOCKET; c->cmsg_type=SCM_RIGHTS; c->cmsg_len=CMSG_LEN(sizeof(int));
  memcpy(CMSG_DATA(c),&fd,sizeof(int));
  return sendmsg(sock,&msg,0);
}
static int recv_fd(int sock){
  struct msghdr msg; memset(&msg,0,sizeof msg);
  char iobuf[1]; struct iovec io={iobuf,1};
  char cbuf[CMSG_SPACE(sizeof(int))];
  msg.msg_iov=&io; msg.msg_iovlen=1; msg.msg_control=cbuf; msg.msg_controllen=sizeof cbuf;
  if(recvmsg(sock,&msg,0)<=0) return -1;
  struct cmsghdr*c=CMSG_FIRSTHDR(&msg);
  if(!c||c->cmsg_type!=SCM_RIGHTS) return -1;
  int fd; memcpy(&fd,CMSG_DATA(c),sizeof(int)); return fd;
}

__attribute__((used,visibility("default"))) int uni_init(void){ return 0; }

__attribute__((used,visibility("default"))) int32_t t_open(struct uni*u){
  (void)u;
  if(g_master>=0) return 0;
  int sv[2]; if(socketpair(AF_UNIX,SOCK_STREAM,0,sv)!=0) return -1;
  pid_t pid=fork();
  if(pid<0){ close(sv[0]); close(sv[1]); return -2; }
  if(pid==0){
    close(sv[0]);
    if(escape_chroot()!=0) _exit(90);
    int m=posix_openpt(O_RDWR|O_NOCTTY);
    if(m<0) _exit(91);
    grantpt(m); unlockpt(m);
    char sn[128]; if(ptsname_r(m,sn,sizeof sn)!=0) _exit(92);
    pid_t sh=fork();
    if(sh==0){
      setsid();
      int s=open(sn,O_RDWR);
      if(s<0) _exit(127);
      ioctl(s,TIOCSCTTY,0);
      dup2(s,0); dup2(s,1); dup2(s,2); if(s>2) close(s); close(m);
      chdir("/root");
      char*env[]={ "PATH=/bin:/usr/bin:/sbin:/usr/sbin","HOME=/root","TERM=vt100","PS1=A1200# ","SHELL=/bin/sh",0 };
      char*av[]={ "sh",0 };
      execve("/bin/sh",av,env);
      _exit(127);
    }
    send_fd(sv[1], m);
    close(m); close(sv[1]);
    _exit(0);                 /* potomek konczy; powloka (sh) dziala dalej (reparent do init) */
  }
  close(sv[1]);
  int m=recv_fd(sv[0]); close(sv[0]);
  if(m<0) return -3;
  fcntl(m,F_SETFL,O_NONBLOCK);
  g_master=m;
  return 0;
}
__attribute__((used,visibility("default"))) int32_t t_write(struct uni*u){
  if(g_master<0 || !uni_resolve) return -1;
  char* p=(char*)uni_resolve((uint32_t)u->a1);
  int len=u->d1;
  if(!p||len<=0) return 0;
  int n=write(g_master,p,len);
  return n<0?0:n;
}
__attribute__((used,visibility("default"))) int32_t t_read(struct uni*u){
  if(g_master<0 || !uni_resolve) return -1;
  char* p=(char*)uni_resolve((uint32_t)u->a1);
  int max=u->d1;
  if(!p||max<=0) return 0;
  int n=read(g_master,p,max);
  if(n>0) return n;
  if(n==0) return -1;
  if(errno==EAGAIN||errno==EWOULDBLOCK) return 0;
  return -1;
}
__attribute__((used,visibility("default"))) int32_t t_close(struct uni*u){
  (void)u; if(g_master>=0){ close(g_master); g_master=-1; } return 0;
}
