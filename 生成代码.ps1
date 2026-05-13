Write-Host "========================================" -ForegroundColor Cyan
Write-Host "gRPC 代码生成脚本 (PowerShell)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[1/4] 检查 protoc 是否安装..." -ForegroundColor Yellow
try {
    $protocVersion = protoc --version 2>$null
    Write-Host "完成: protoc 已安装 ($protocVersion)" -ForegroundColor Green
} catch {
    Write-Host "错误: protoc 未找到！" -ForegroundColor Red
    Write-Host "请先安装 Protocol Buffers 编译器。"
    Write-Host "参考: 安装指南.md 第三步"
    Read-Host "按回车键退出"
    exit 1
}
Write-Host ""

Write-Host "[2/4] 检查 protoc-gen-go 插件..." -ForegroundColor Yellow
try {
    $goVersion = protoc-gen-go --version 2>$null
    Write-Host "完成: protoc-gen-go 已安装" -ForegroundColor Green
} catch {
    Write-Host "错误: protoc-gen-go 未找到！" -ForegroundColor Red
    Write-Host "请运行: go install google.golang.org/protobuf/cmd/protoc-gen-go@latest"
    Write-Host "并确保 `$env:GOPATH\bin 在 PATH 中"
    Read-Host "按回车键退出"
    exit 1
}
Write-Host ""

Write-Host "[3/4] 检查 protoc-gen-go-grpc 插件..." -ForegroundColor Yellow
try {
    $grpcVersion = protoc-gen-go-grpc --version 2>$null
    Write-Host "完成: protoc-gen-go-grpc 已安装" -ForegroundColor Green
} catch {
    Write-Host "错误: protoc-gen-go-grpc 未找到！" -ForegroundColor Red
    Write-Host "请运行: go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest"
    Write-Host "并确保 `$env:GOPATH\bin 在 PATH 中"
    Read-Host "按回车键退出"
    exit 1
}
Write-Host ""

Write-Host "[4/4] 正在生成 gRPC 代码..." -ForegroundColor Yellow
protoc --go_out=. --go_opt=paths=source_relative --go-grpc_out=. --go-grpc_opt=paths=source_relative proto/shortlink.proto

if ($LASTEXITCODE -ne 0) {
    Write-Host "错误: 代码生成失败！" -ForegroundColor Red
    Read-Host "按回车键退出"
    exit 1
}

Write-Host "完成: 代码生成成功！" -ForegroundColor Green
Write-Host ""
Write-Host "生成的文件:"
Write-Host "  - proto\shortlink.pb.go"
Write-Host "  - proto\shortlink_grpc.pb.go"
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "下一步: 运行 go mod tidy 下载依赖" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Read-Host "按回车键退出"
