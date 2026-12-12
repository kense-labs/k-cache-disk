# k-cache-disk

K0683 · 本地文件缓存 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

受信私有目录中的单写者 LRU 文件缓存。按访问顺序重写带 SHA-256 校验的单一镜像，键为 1 至 255 字节，最多 64 项，值合计至多 1 MiB。键不参与路径构造。重开恢复顺序和占用，统计与逻辑时间从新会话开始。预算不含元数据、临时镜像和原子替换期间的副本。不保证并发写入、崩溃持久性或对抗恶意改写。

## 使用与验证

在消费项目运行 `k add kense-labs/k-cache-disk` 和 `k lock`，然后在源码中使用 `import cache_disk;`。

[实现](cache_disk.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三档条目上限、三档字节上限、五种新值长度与三个查询键，按剩余槽位和字节数独立计算应保留项。临时文件另测重排、重开、超限、损坏及峰值。未遍历任意访问轨迹与 I/O 中断。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
