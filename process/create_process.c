#include<stdio.h>
#include<stdlib.h>
#include<unistd.h>
#include<sys/types.h>
static void errExit(const char *msg){
perror(msg);
exit(0);
}
static int idata =111;
int  main(void){
int istack=222;
pid_t childpid;
childpid=fork();
if(childpid==-1){
errExit("Fork");
}
else if(childpid==0)
{
idata*=3;
istack*=3;
}
else
{
sleep(3);
}

 printf("PID = %ld %s idata = %d istack = %d\n",
           (long)getpid(),
           (childpid == 0) ? "(child)" : "(parent)",
           idata,
           istack);

    return 0;
}
