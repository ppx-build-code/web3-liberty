### 研究报告
#### 功能架构图
分层架构以及账户状态存储模型
![alt text](image.png)
##### les协议-（light ethereum subprotocol）
全节点提供数据，轻节点通过 proof证明数据真实性
特点
- 无需保存数据，也能比中心化 API更具信任

安全性依赖：
- 区跨头通过共识算法验证（pow\pos)
- 所有状态通过MPT证明验证
- 信任最少，不依赖单一节点

##### 默克尔树实现
基于前缀树、压缩前缀树（帕特里夏树）、哈希树（默克尔树）实现
- 前缀树和压缩前缀树提供快速查找数据的能力
- 默克尔树提供数据防篡改能力
  - 按层级来收敛计算父节点hash值，直至计算到root节点
  - 每个叶子节点的变动都会触发父节点及以上的节点重新计算hash值

#### 部署私有链

尝试了两种方案，最终使用方案二

方案一：由于直接通过 brew 的方式安装的 geth，没有 bootnode 工具，没使用其能力，版本为 1.16.4，该版本已升级为 pos，故需要安装执行节点、共识节点、验证者节点，最开始后两者准备用 lighthouse，但发现其不能支持私链，只能使用 teku,而teku对机器的要求较高，考虑可能还要装一堆依赖，而且版本兼容上可能还有未知的坑，最终放弃

方案二：直接从官网下载geth1.13，按照官网配置私链的方式操作，成功出块


- 创建genesis、节点目录
  ```
  touch genesis.json
  
  mkdir node1 node2
  ```
- 给两个节点创建账号
  ```
  geth --datadir node1 account new
  geth --datadir node2 account new
  ```
- 定义genesis.json配置
  ```
  {
    "config": {
      "chainId": 123454321,
      "homesteadBlock": 0,
      "eip150Block": 0,
      "eip155Block": 0,
      "eip158Block": 0,
      "byzantiumBlock": 0,
      "constantinopleBlock": 0,
      "petersburgBlock": 0,
      "istanbulBlock": 0,
      "muirGlacierBlock": 0,
      "berlinBlock": 0,
      "londonBlock": 0,
      "arrowGlacierBlock": 0,
      "grayGlacierBlock": 0,
      "terminalTotalDifficulty": 1,
      "clique": {
        "period": 5,
        "epoch": 30000
      }
    },
    "difficulty": "1",
    "gasLimit": "800000000",
    "extradata": "0x0000000000000000000000000000000000000000000000000000000000000000ef0665f01e908006e862301A2E566BF63C0747080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    "alloc": {
      "ef0665f01e908006e862301A2E566BF63C074708": { "balance": "99000000000000000000" },
      "5Ff17F6b85A6c8cd87CdE2Ea2c9d2Bd3143bb9c7": { "balance": "99000000000000000000" }
    }
  }
  ```
- 节点1、2基于 genesis.json初始化
  ```
  geth init --datadir node1 genesis.json
  geth init --datadir node2 genesis.json
  ```
- 启动节点
  
  节点 node1 负责在本地执行交易验证，无需钱包密码
  节点 node2 负责暴露服务，连接区块链浏览器
  ```
  # 引导节点
  bootnode -genkey boot.key
  bootnode -nodekey boot.key -addr :30305


    geth --datadir node1 --port 30306  --networkid 123454321 --unlock 0xef0665f01e908006e862301A2E566BF63C074708 --password node1/password.txt --authrpc.port 8551 --mine --miner.etherbase 0xef0665f01e908006e862301A2E566BF63C074708

  
    geth --datadir node2 --port 30307 --http --http.addr 0.0.0.0 --http.port 8547 --http.corsdomain "*" --http.vhosts "*" --http.api eth,net,web3,miner,admin,debug  --networkid 123454321 --bootnodes enode://25bbe2c60e59c05a3057d544f267eca2cb8418b17a395d56d20fe5ee4ba5e0c319b5ae1702f43e4c3b7a174d89f30a52d5f5268046f3518556bd97aa88b224e6@127.0.0.1:0?discport=30305 --authrpc.port 8552

  ```
- metamask 交易截图

![alt text](<截屏2025-12-03 14.10.19.png>)
![alt text](<截屏2025-12-03 14.06.35.png>)
