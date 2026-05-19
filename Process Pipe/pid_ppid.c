#include<stdio.h>
#include<unistd.h>
int main()
{
    printf("My pid is :%d\n",getpid());
    printf("My parent PID =%d\n",getppid());

}