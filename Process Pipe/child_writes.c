#include<stdio.h>
#include<unistd.h>
#include<sys/wait.h>
#include<stdlib.h>
int main()
{
    __pid_t pid=fork();

    if(pid==0) 
    {
        FILE *fp=fopen("data.txt","w");
        fprintf(fp,"Hello from child\n");
        fclose(fp);
        exit(0);
    }
    else
    {
        wait(NULL);
        FILE *fp=fopen("data.txt","r");
        char line[100];
        fgets(line,sizeof(line),fp);
        printf("%s",line);
        fclose(fp);
    }
}