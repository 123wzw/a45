@echo off
echo ========================================
echo gRPC 代码生成脚本
echo ========================================
echo.

echo [1/4] 检查 protoc 是否安装...
protoc --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: protoc 未找到！
    echo 请先安装 Protocol Buffers 编译器。
    echo 参考: 安装指南.md 第三步
    pause
    exit /b 1
)
echo 完成: protoc 已安装
echo.

echo [2/4] 检查 protoc-gen-go 插件...
protoc-gen-go --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: protoc-gen-go 未找到！
    echo 请运行: go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
    echo 并确保 %%GOPATH%%\bin 在 PATH 中
    pause
    exit /b 1
)
echo 完成: protoc-gen-go 已安装
echo.

echo [3/4] 检查 protoc-gen-go-grpc 插件...
protoc-gen-go-grpc --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: protoc-gen-go-grpc 未找到！
    echo 请运行: go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
    echo 并确保 %%GOPATH%%\bin 在 PATH 中
    pause
    exit /b 1
)
echo 完成: protoc-gen-go-grpc 已安装
echo.

echo [4/4] 正在生成 gRPC 代码...
protoc --go_out=. --go_opt=paths=source_relative --go-grpc_out=. --go-grpc_opt=paths=source_relative proto/shortlink.proto

if %errorlevel% neq 0 (
    echo 错误: 代码生成失败！
    pause
    exit /b 1
)

echo 完成: 代码生成成功！
echo.
echo 生成的文件:
echo   - proto\shortlink.pb.go
echo   - proto\shortlink_grpc.pb.go
echo.
echo ========================================
echo 下一步: 运行 go mod tidy 下载依赖
echo ========================================
pause
