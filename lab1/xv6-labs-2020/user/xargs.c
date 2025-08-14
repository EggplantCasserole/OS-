#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/param.h"

#define MAXN 1024

int
main(int argc, char *argv[])
{
    if (argc < 2) {
        fprintf(2, "usage: xargs command\n");
        exit(1);
    }
    char * argvs[MAXARG];
    // 索引
    int index = 0;
    for (int i = 1; i < argc; ++i) {
        argvs[index++] = argv[i];
    }
    char buf[MAXN] = {"\0"};
    
    int n;
    while((n = read(0, buf, MAXN)) > 0 ) {
		char temp[MAXN] = {"\0"};
        argvs[index] = temp;
        for(int i = 0; i < strlen(buf); ++i) {
            if(buf[i] == '\n') {
                if (fork() == 0) {
                    exec(argv[1], argvs);
                }
                // 等待子线程执行完毕
                wait(0);
            } else {
                // 否则，读取管道的输出作为输入
                temp[i] = buf[i];
            }
        }
    }
    exit(0);
}

