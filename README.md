#个人主页

GitHub 仓库：https://github.com/2026404452/first-work

##项目说明

自我介绍，用纯 HTML 编写的静态页面，用 Docker 部署。

##运行方式

单容器：

```
docker build -t my-homepage .
docker run -d --name homepage -p 12312:80 my-homepage
```

双容器（Compose）：

```
docker compose up -d --build
```

浏览器访问 http://localhost:12312

##访问截图

![访问 localhost:12312](screenshot.png)

任务三问题：

**1. Dockerfile 里需要哪些指令？每一行分别做什么？**

FROM nginx:1.27-alpine：使用 nginx 1.27 的 alpine 版本作为基础镜像，类似头文件但这个指令是继承官方镜像不只是声明

LABEL maintainer="2026404452"  添加一个标签，类似注释，但不会被"编译"掉

COPY index.html /usr/share/nginx/html/index.html 顾名思义，将本地的文件copy到镜像里的/usr/share/nginx/html/index.html这里，也就是nginx默认的网站存放目录

EXPOSE 80  类似LABEL，声明监听的接口，都是元数据

CMD ["nginx", "-g", "daemon off;"] 启动时执行的命令，让nginx进入前台运行，让容器不会因为进程结束而停止，-g传全局配置参数，daemon off关闭守护进程模式来让nginx进入前台运行

**2. 为什么选 nginx 作为基础镜像？页面文件应该放进容器里的哪个目录？**

nginx是成熟web服务器，稳定而且性能高，体积小。文件应放在nginx默认的网页存放目录里

**3. EXPOSE 声明的端口，和运行时把端口映射到宿主机，有什么区别？**

EXPOSE类似注释解释用哪个端口，本身并无实际效果，是给人看的。另一个则是实现端口映射到宿主机。

**4. 修改页面后为什么要重新构建镜像？只重启容器行不行？**

**只重启容器就好像c只运行不编译，只有重新构建镜像才算是编译。**

**5. Dockerfile 里的 ENV 是什么？如何指定环境变量？什么情况下需要设置环境变量？**

**ENV是用于设置环境变量的指令，供容器内进程读取，指定方式是键值对，多变量或继承。需要配置运行路径，指定软件版本，设置应用参数及区分环境时设置环境变量**

任务四问题；

1.nginx:1.27-alpine和nginx:latest的区别是一个是固定版本一个是最新版本（latest），latest 会随更新变化导致构建不可复现。alpine，slim，bookworm三者代表镜像基于的底层系统，区别是三者体积和兼容性依次上升。

2.library/nginx 是 Docker Hub 官方镜像，由 nginx 官方维护，配置路径标准（网页根目录

/usr/share/nginx/html），文档多、最通用；bitnami/nginx 是 Bitnami 公司维护的第三方

镜像，预配置好、默认非 root 运行更安全，但配置路径不同（网页根目录是 /app），照官方

教程写的配置未必适用。

3.我选的是library/nginx，固定版本 nginx:1.27-alpine。首先官方维护的nginx更加可信和标准，其次固定版本可以让镜像更稳定，不会出现像NULL和nullptr这种语法的问题

任务五问题：

1. docker-compose 是什么？和手动起单个容器相比有什么好处？

docker-compose 是多容器编排工具，用一个 docker-compose.yml 文件把多个容器、端口、网络、数据卷都描述清楚，再用一条命令统一启动和停止。相比手动一个个 docker run，好处是：配置集中写在一个文件里、可版本控制、换机器也能复现；一条 docker compose up -d 起全部、docker compose down 停全部；容器之间用服务名互相访问，不用记 IP。

2. Compose 文件里怎么定义两个服务？哪个服务需要发布端口？

在 services 下定义 web 和 proxy 两个服务。web 用 build: . 从当前目录的 Dockerfile 构建；proxy 用 nginx:1.27-alpine 镜像并挂载反向代理配置。只有 proxy 需要 ports: - "12312:80" 把端口发布到宿主机，因为它是唯一对外的入口；web 不发布端口。

3. proxy 如何用服务名访问 web？为什么 web 不需要发布端口？

proxy 的 nginx 配置里写 proxy_pass http://web:80;，其中 web 是 Compose 的服务名，Docker 内置 DNS 会把它解析成 web 容器的 IP，所以 proxy 能直接找到 web。web 不需要发布端口，因为外部请求全部先到 proxy，再由 proxy 在 Docker 内部网络里转发给 web；web 对宿主机不可见，更安全。

4. 两个容器默认在什么网络里？服务名是怎么解析成 IP 的？

Compose 会为项目创建一个默认的 bridge 桥接网络，同一份 Compose 文件里的服务默认都加入它；也可以显式声明一个自定义 bridge 网络（如 homepage-net），效果一样。服务名解析靠 Docker 的嵌入式 DNS：容器启动后服务名被注册为 DNS 记录，proxy 查询 web 时 DNS 返回 web 容器的 IP。容器重建后 IP 变了也没关系，服务名不变照样能找到。

5. depends_on 能保证 web 已经准备好接收请求吗？

不能。depends_on 只保证启动顺序（先启动 web 再启动 proxy），不保证 web 里的 nginx 已经完成初始化、可以处理请求。要真正确认就绪，需要配合 healthcheck 健康检查并使用 depends_on: condition: service_healthy，或在应用层做重试。本例中 nginx 启动很快，影响不大，但概念上 depends_on 不等于"已准备好"。
