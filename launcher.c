// GeminiDictate.app 的主程序：通过 zsh（读取 ~/.zshenv 里的 GEMINI_API_KEY）
// 启动 venv 里的 python 跑 dictate.py。它自己留作父进程，
// 让麦克风、辅助功能、输入监控权限都记在这个 App 名下。
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <sys/wait.h>

extern char **environ;
static pid_t child = 0;

static void forward(int sig) {
    if (child > 0) kill(child, sig);
}

int main(void) {
    const char *cmd =
        "cd '" PROJECT_DIR "' && exec ./.venv/bin/python -u dictate.py";
    char *argv[] = {"/bin/zsh", "-c", (char *)cmd, NULL};

    signal(SIGTERM, forward);
    signal(SIGINT, forward);
    signal(SIGHUP, forward);

    if (posix_spawn(&child, argv[0], NULL, NULL, argv, environ) != 0) {
        perror("posix_spawn");
        return 1;
    }
    int status = 0;
    while (waitpid(child, &status, 0) < 0) {}
    return WIFEXITED(status) ? WEXITSTATUS(status) : 1;
}
