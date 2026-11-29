## ca-certificates / Centos7 / Base EL9 <!-- omit in toc -->

- [需要的yum源文件](#需要的yum源文件)
- [经过编译测试的参数](#经过编译测试的参数)

### 需要的yum源文件
- CentOS-Base.repo
- epel.repo

### 经过编译测试的参数
| build-arg | arg-value | 来源 |
|     :-    |     :-    | --- |
| `RELEASE_TIME`        | `1` | - |
| `SOURCE_FILE`        | `ca-certificates-2026.2.92_v9.0.319-91.3.el9.src.rpm` | https://mirror.stream.centos.org/9-stream/BaseOS/source/tree/Packages/ |
| `SOURCE_FILE_SHA256` | `d42fa72631d81bd0b636d77eea6431b609c188420d64e56e1a99e2d04e48e689` | - |
