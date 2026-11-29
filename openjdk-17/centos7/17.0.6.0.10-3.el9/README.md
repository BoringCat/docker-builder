## OpenJDK17 / Centos7 / 17.0.6.0.10 EL9 <!-- omit in toc -->

- [需要的yum源文件](#需要的yum源文件)
- [经过编译测试的参数](#经过编译测试的参数)

### 需要的yum源文件
- CentOS-Base.repo
- epel.repo
- CentOS-SCLo-scl.repo
- CentOS-SCLo-scl-rh.repo

### 经过编译测试的参数
java-17-openjdk-17.0.6.0.10-3.el9.src.rpm
| build-arg | arg-value | 来源 |
|     :-    |     :-    | --- |
| `RELEASE_TIME`              | `3` | - |
| `OPENJDK_FILE`              | `java-17-openjdk-17.0.6.0.10-3.el9.src.rpm` | https://mirror.stream.centos.org/9-stream/AppStream/source/tree/Packages/ （已删除） |
| `OPENJDK_FILE_SHA256`       | `4986d30fcbae7c98a2d0c1a2dc74c72b919b3e3d77f889abf06761d55da11da4` | - |
| `BOOTJDK_FILE`              | `openjdk-17.0.2_linux-x64_bin.tar.gz` | https://jdk.java.net/archive/ |
| `BOOTJDK_FILE_SHA256`       | `0022753d0cceecacdd3a795dd4cea2bd7ffdf9dc06e22ffd1be98411742fbb44` | - |
| `JAVAPACKAGES_FILE`         | `javapackages-filesystem-5.3.0-2.el7.noarch.rpm` | [javapackages-filesystem](../../../javapackages-tools/centos7/el8) |
