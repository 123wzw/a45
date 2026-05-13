# gRPC 短链接微服务

使用 Go 语言和 gRPC 框架实现的短链接微服务。

## 项目结构

```
.
├── proto/
│   └── shortlink.proto    # Protobuf 定义文件
├── main.go                # gRPC 服务端
├── client.go              # gRPC 客户端
├── go.mod                 # Go 模块文件
└── README.md              # 说明文档
```

## 前置条件

1. **安装 Go** (1.16+ 版本)
   - 下载地址：https://golang.org/dl/

2. **安装 Protocol Buffers 编译器** (protoc)
   - 下载地址：https://github.com/protocolbuffers/protobuf/releases
   - 将 `bin` 目录添加到 PATH 环境变量

3. **安装 Go 插件**
   ```bash
   go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.31
   go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.3
   ```
   - 确保 `$GOPATH/bin` (或 `$HOME/go/bin`) 在 PATH 中

## 生成 gRPC 代码

在项目根目录执行：

```bash
protoc --go_out=. --go-grpc_out=. proto/shortlink.proto
```

这将在 `proto/` 目录下生成：
- `shortlink.pb.go` (Protobuf 消息代码)
- `shortlink_grpc.pb.go` (gRPC 服务和客户端代码)

## 下载依赖

```bash
go mod tidy
```

## 运行服务

### 启动服务端

```bash
go run main.go
```

服务将在 `localhost:50051` 启动。

### 运行客户端（新终端）

```bash
go run client.go
```

## 功能说明

### RPC 方法

1. **CreateShortLink** - 创建短链接
   - 输入：长链接字符串
   - 输出：短链接 ID（自增数字）

2. **GetLongLink** - 获取原始长链接
   - 输入：短链接 ID
   - 输出：原始长链接
   - 说明：每次调用会自动增加该短链接的访问计数

3. **GetLinkStats** - 获取短链接访问统计
   - 输入：短链接 ID
   - 输出：短链接 ID、原始长链接、访问次数

### 存储

- 使用内存中的 `map` 存储短链接映射
- 使用内存中的 `map` 存储访问计数
- 使用 `sync.Mutex` 保证并发安全
- 服务重启后数据会丢失

## 示例输出

**服务端：**
```
2024/01/01 12:00:00 Server listening on :50051
2024/01/01 12:00:01 Created short link: 1 -> https://www.google.com
2024/01/01 12:00:01 Retrieved long link: 1 -> https://www.google.com (visit count: 1)
2024/01/01 12:00:01 Retrieved long link: 1 -> https://www.google.com (visit count: 2)
2024/01/01 12:00:01 Retrieved long link: 1 -> https://www.google.com (visit count: 3)
2024/01/01 12:00:01 Get stats for 1: visit count = 3
```

**客户端：**
```
2024/01/01 12:00:01 [创建] 1 -> https://www.google.com
2024/01/01 12:00:01 [访问] 1 被访问 3 次
2024/01/01 12:00:01 [统计] 1 -> https://www.google.com, 访问次数: 3
2024/01/01 12:00:01 ========================================
2024/01/01 12:00:01 所有测试通过！访问统计功能正常工作！
2024/01/01 12:00:01 ========================================
```
