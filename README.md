#个人主页

##项目说明

自我介绍，用html编写

##运行方式

UTF-8编写，浏览器解析

任务三问题：

**1. Dockerfile 里需要哪些指令？每一行分别做什么？**

FROM nginx:alpine：使用nginx的alpine版本的镜像作为基础镜像，类似头文件但这个指令是继承官方镜像不只是声明

LABEL maintainer="2026404452"  添加一个标签，类似注释，但不会被"编译"掉

COPY index.html /usr/share/nginx/html/index.html 顾名思义，将本地的文件copy到镜像里的/usr/share/nginx/html/index.html这里，也就是nginx默认的网站存放目录

EXPOSE 80  类似LABEL，声明监听的接口，都是元数据

CMD ["nginx", "-g", "daemon off;"] 启动时执行的命令，让nginx进入前台运行，让容器不会因为进程结束而停止，-g传全局配置参数，daemon off关闭守护进程模式来让nginx进入前台运行

**2. 为什么选 nginx 作为基础镜像？页面文件应该放进容器里的哪个目录？s**

nginx是成熟web服务器，稳定而且性能高，体积小。文件应放在nginx默认的网页存放目录里

**3. EXPOSE 声明的端口，和运行时把端口映射到宿主机，有什么区别？**

EXPOSE类似注释解释用哪个端口，本身并无实际效果，是给人看的。另一个则是实现端口映射到宿主机。

**4. 修改页面后为什么要重新构建镜像？只重启容器行不行？**

**只重启容器就好像c只运行不编译，只有重新构建镜像才算是编译。**

**5. Dockerfile 里的 ENV 是什么？如何指定环境变量？什么情况下需要设置环境变量？**

**ENV是用于设置环境变量的指令，供容器内进程读取，指定方式是键值对，多变量或继承。需要配置运行路径，指定软件版本，设置应用参数及区分环境时设置环境变量**

任务四问题；

1.nginx:1.23-alpine和nginx:latest的区别是一个是特定版本一个是最新版本（latest）。alpine，slim，bookworm三者代表镜像基于的底层系统，区别是三者体积和兼容性依次上升。

2.library/nginx 是 Docker Hub 官方镜像，由 nginx 官方维护，配置路径标准（网页根目录

/usr/share/nginx/html），文档多、最通用；bitnami/nginx 是 Bitnami 公司维护的第三方

镜像，预配置好、默认非 root 运行更安全，但配置路径不同（网页根目录是 /app），照官方

教程写的配置未必适用。

3.我选的是library/nginx，固定版本 nginx:1.27-alpine。首先官方维护的nginx更加可信和标准，其次固定版本可以让镜像更稳定，不会出现像NULL和nullptr这种语法的问题
