# Crown IoTDB 客户端

[English](README.md) | 中文

一个 ORM 风格的 Python 客户端，把模型类映射到 Apache IoTDB，并通过 REST v2
接口以 Tree 数据模型与服务端交互。

[![CI](https://github.com/iotdb-ecosystem/crown-iotdb-client/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/iotdb-ecosystem/crown-iotdb-client/actions/workflows/ci.yml)

## 功能

- 把一个 `Model` 子类映射为一个 IoTDB 设备，普通字段映射为测点，
  `PrimaryKeyField` 映射为 `time` 列。
- Table 模式下，一个 `Model` 子类映射为一张表；`Meta` 中声明的字段作为标签列，
  模型属性作为数据列，`PrimaryKeyField` 映射为 `time` 列。
- 编译查询、插入和 `CREATE TIMESERIES` DDL，对所有参数做转义，然后把 SQL 发送到
  `POST /rest/v2/query`（读取）或 `POST /rest/v2/nonQuery`（写入与 DDL）。
- 使用 HTTP Basic 认证，支持 `https`、`verify`、`timeout`，并按配置的
  `timestamp_precision`（`ms`、`us` 或 `ns`）把 Python `datetime` 转换为 UTC
  时间戳数字。

## 兼容性

| 组件 | 支持情况 |
| --- | --- |
| Apache IoTDB 服务端 | 2.0.x，且已启用 REST v2 服务（默认端口 `18080`） |
| 数据模型 | Tree（`root.<database>.<device>.<measurement>`）和 Table |
| 协议 | Tree 使用 REST v2；Table 使用 REST v1；均支持 Basic 认证 |
| Python | 3.9 和 3.12（两者均在 CI 中运行） |

唯一的运行时依赖是 `requests>=2.23.0`。本项目不实现
跨多个 REST 请求的事务：服务端在收到写入后立即提交，因此 `commit()` 与
`rollback()` 无法撤销已完成的写入。

## 构建

需要 Python 3.9 或更高版本，以及可访问的 PyPI 源。

```sh
git clone https://github.com/iotdb-ecosystem/crown-iotdb-client.git
cd crown-iotdb-client
python -m venv .venv
. .venv/bin/activate
python -m pip install -e .
```

本项目未发布到 PyPI；请从克隆的仓库安装。

## 测试

```sh
python -m pip install -r requirements-dev.txt
python -m pytest -q test_iotdb.py
```

CI 运行的就是这条命令。`test_iotdb.py` 完全离线：它用假对象替换 HTTP 会话，
因此不需要 IoTDB 服务端，并逐字段断言返回结果。

## 配置

`IoTDBDatabase(database, **options)`；`database` 是形如 `root.sg` 的 Tree 路径，
所有模型设备都在其下创建。

| 参数 | 默认值 | 含义 |
| --- | --- | --- |
| `host` | `localhost` | IoTDB REST 主机 |
| `port` | `18080` | IoTDB REST 端口 |
| `user` / `passwd` | `root` / `root` | Basic 认证凭据 |
| `timeout` | `10` | 请求超时（秒） |
| `https` | `False` | 使用 `https` 而不是 `http` |
| `verify` | `True` | 是否校验 TLS 证书 |
| `timestamp_precision` | `ms` | `ms`、`us` 或 `ns`；必须与服务端一致 |
| `row_limit` | `10000` | 为正数时随查询发送；`-1` 表示不发送 |
| `model` | `tree` | `tree` 或 `table` |

```python
db = IoTDBDatabase('root.sg', host='127.0.0.1', port=18080,
                   user='root', passwd='root', timeout=10,
                   timestamp_precision='ms', row_limit=-1)
```

Table 模式应传入当前数据库名，并显式设置 `model='table'`。例如：

```python
db = IoTDBDatabase('telemetry', model='table')
```

## 用法

```python
from crown import IoTDBDatabase, Model, FloatField, PrimaryKeyField

db = IoTDBDatabase('root.sg', host='127.0.0.1', port=18080)

class Sensor(Model):
    temperature = FloatField()
    ts = PrimaryKeyField()

    class Meta:
        database = db
        db_table = 'sensor1'

Sensor.create_table(safe=True)  # 惰性连接，并先创建 root.sg
Sensor.insert(temperature=21.5)
latest = Sensor.select().desc().one()
db.close()
```

## 项目状态

独立项目。在此维护；欢迎贡献与商谈采用事宜。

## 许可证

Apache-2.0，详见 [LICENSE](LICENSE)。本项目源自 'machine' 于 2020 年开发的 crown
ORM（MIT），详见 [NOTICE](NOTICE) 与 licenses/MIT.txt。
