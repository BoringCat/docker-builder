## OpenJDK17 / Centos7 / Base 17.0.21.1.2 EL9 <!-- omit in toc -->

- [需要的yum源文件](#需要的yum源文件)
- [经过编译测试的参数](#经过编译测试的参数)

### 需要的yum源文件
- CentOS-Base.repo
- epel.repo
- CentOS-SCLo-scl.repo
- CentOS-SCLo-scl-rh.repo

### 经过编译测试的参数
| build-arg | arg-value | 来源 |
|     :-    |     :-    | --- |
| `RELEASE_TIME`        | `1` | - |
| `OPENJDK_FILE`        | `openjdk-17.0.21.1.2-2.2.el9.src.rpm` | https://mirror.stream.centos.org/9-stream/AppStream/source/tree/Packages/ |
| `OPENJDK_FILE_SHA256` | `893b0638d00bb7bd90b073d3a8a51a80cad73f93b3d59acdcdd067124d5d22fe` | - |
| `BOOTJDK_FILE`        | `openjdk-17.0.2_linux-x64_bin.tar.gz` | https://jdk.java.net/archive/ |
| `BOOTJDK_FILE_SHA256` | `0022753d0cceecacdd3a795dd4cea2bd7ffdf9dc06e22ffd1be98411742fbb44` |
| `JAVAPACKAGES_FILE`   | `javapackages-filesystem-5.3.0-2.el7.noarch.rpm` | [javapackages-filesystem](../../../javapackages-tools/centos7/el8) |
| `CA_CERT_FILE`        | `ca-certificates-2026.2.92_v9.0.319-91.3.el7.noarch.rpm` | [ca-certificates](../../../ca-certificates/centos7/el9) |
| `TZDATA_JAVA_FILE`    | `tzdata-java-2026f-1.el7.noarch.rpm` | [tzdata-java](../../../tzdata/centos7/el9) |
