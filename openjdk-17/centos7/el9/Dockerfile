
FROM quay.io/centos/centos:stream9 AS spec-generator
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && dnf install -y rpmdevtools\
 && groupadd mock\
 && useradd mockbuild -m -G mock

USER mockbuild
WORKDIR /home/mockbuild

ARG OPENJDK_FILE=java-17-openjdk-17.0.6.0.10-3.el9.src.rpm
ARG OPENJDK_FILE_SHA256=4986d30fcbae7c98a2d0c1a2dc74c72b919b3e3d77f889abf06761d55da11da4
ARG RELEASE_TIME=1
COPY sources/${OPENJDK_FILE} /home/mockbuild/sources/

RUN set -x\
 && sha256sum -c <<< "${OPENJDK_FILE_SHA256} /home/mockbuild/sources/${OPENJDK_FILE}"\
 && rpmdev-setuptree\
 && rpm -ivh /home/mockbuild/sources/${OPENJDK_FILE}\
 && sed -e 's/^%global rpmrelease .*/%global rpmrelease '${RELEASE_TIME}'/' -i /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec\
 && rpmspec -D 'dist .el7'\
    --without slowdebug\
    --without fastdebug\
    --without system_libs\
    -P /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec\
 | sed -e '/Recommends:/d'\
       -e '/Suggests:/d'\
       -e '/: crypto-policies/d'\
       -e '/BuildRequires: java-17/d'\
       -e '/%package debug/,/^$/d'\
       -e '/# Check system crypto/,/^$/d'\
       -e 's~-specs=\S*-annobin-\w*~~g'\
 > /tmp/java-17-openjdk.spec
# sed修改
## /Recommends:/d;/Suggests:/d: centos7 的 rpm-build 不支持这两个标签
## /: crypto-policies/d: centos7 没有 crypto-policies 包
## /BuildRequires: java-17/d: 使用 java/GA/jdk17.0.2 作为 bootjdk，因此不需要编译依赖 java-17
## /# Check system crypto/,/^$/d: 去掉了 crypto-policies，所以也去掉测试用例
## /%package debug/,/^$/d: centos7 的 rpm-build 默认就有 debuginfo 配置
## s~-specs=\S*-annobin-\w*~~g: centos7 的 redhat-rpm-config 没有 annobin

FROM quay.io/centos/centos:7 AS centos7-env
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
COPY --chown=root:root yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && yum install -y '@Development Tools' rpmdevtools sudo ca-certificates unzip vim epel-release\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild

COPY --chown=root:root yum.repos.d/ /etc/yum.repos.d/

USER mockbuild
WORKDIR /home/mockbuild

FROM centos7-env AS builder

# 安装 gcc-11
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sudo yum install -y centos-release-scl.noarch centos-release-scl-rh.noarch\
 && sudo yum install -y devtoolset-11-gcc-c++ libstdc++-static redhat-rpm-config

# 安装 bootjdk
ARG BOOTJDK_FILE=openjdk-17.0.2_linux-x64_bin.tar.gz
ARG BOOTJDK_FILE_SHA256=0022753d0cceecacdd3a795dd4cea2bd7ffdf9dc06e22ffd1be98411742fbb44
COPY sources/${BOOTJDK_FILE} /home/mockbuild/sources/
RUN set -x\
 && sha256sum -c <<< "${BOOTJDK_FILE_SHA256} /home/mockbuild/sources/${BOOTJDK_FILE}"\
 && sudo mkdir -p /usr/lib/jvm/java-17-openjdk\
 && sudo tar -C /usr/lib/jvm/java-17-openjdk --strip-components=1 -xf /home/mockbuild/sources/${BOOTJDK_FILE}

# 安装源码包
ARG OPENJDK_FILE=java-17-openjdk-17.0.6.0.10-3.el9.src.rpm
ARG OPENJDK_FILE_SHA256=4986d30fcbae7c98a2d0c1a2dc74c72b919b3e3d77f889abf06761d55da11da4
COPY sources/${OPENJDK_FILE} /home/mockbuild/sources/
RUN set -x\
 && sha256sum -c <<< "${OPENJDK_FILE_SHA256} /home/mockbuild/sources/${OPENJDK_FILE}"\
 && rpmdev-setuptree\
 && rpm -ivh /home/mockbuild/sources/${OPENJDK_FILE}

COPY --from=spec-generator --chown=mockbuild:mock /tmp/java-17-openjdk.spec /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec

# 安装依赖
ARG JAVAPACKAGES_FILE=javapackages-filesystem-5.3.0-2.el7.noarch.rpm
ARG JAVAPACKAGES_FILE_SHA256=5487e911b2b7a7e1b0b2485c98b207946e27d31ffbe0184a8ebd7e4c86cc62eb
COPY sources/${JAVAPACKAGES_FILE} /home/mockbuild/sources/
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sha256sum -c <<< "${JAVAPACKAGES_FILE_SHA256} /home/mockbuild/sources/${JAVAPACKAGES_FILE}"\
 && sudo rpm -ivh /home/mockbuild/sources/${JAVAPACKAGES_FILE}\
 && sudo yum-builddep --disablerepo='centos-sclo-*' -y /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec

# 构建（>30min）
RUN set -x\
 && source /opt/rh/devtoolset-11/enable\
 && rpmbuild -ba /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
