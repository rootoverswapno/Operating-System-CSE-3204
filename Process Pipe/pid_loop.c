#include<stdio.h>
#include<unistd.h>
int main()
{
for(int i=0;i<10;++i)
{
    printf("process id  is :%d\n",getpid());
    printf("Process parent id is :%d\n",getppid());
    sleep(2);
}

}