
FROM quay.io/centos/centos:stream9 AS spec-generator
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && dnf install -y rpmdevtools\
 && groupadd mock\
 && useradd mockbuild -m -G mock

USER mockbuild
WORKDIR /home/mockbuild

ARG OPENJDK_FILE=java-17-openjdk-17.0.21.1.2-2.2.el9.src.rpm
ARG OPENJDK_FILE_SHA256=893b0638d00bb7bd90b073d3a8a51a80cad73f93b3d59acdcdd067124d5d22fe
ARG RELEASE_TIME=1
COPY sources/${OPENJDK_FILE} /home/mockbuild/sources/

RUN set -x\
 && sha256sum -c <<< "${OPENJDK_FILE_SHA256} /home/mockbuild/sources/${OPENJDK_FILE}"\
 && rpmdev-setuptree\
 && rpm -ivh /home/mockbuild/sources/${OPENJDK_FILE}\
 && sed -i /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec\
      -e 's/^%global rpmrelease .*/%global rpmrelease '${RELEASE_TIME}'/'\
      -e 's/^%global portablesuffix el[0-9]\+/%global portablesuffix el7/'\
      -e '/^Source0:/s~https://openjdk-sources.osci.io/openjdk%{featurever}/~~'\
      -e 's~/builddir/build/BUILD~%{_builddir}~g'\
 && rpmspec -D 'dist .el7'\
    -D 'rhel 7'\
    --without slowdebug\
    --without fastdebug\
    --without fresh_libjvm\
    -P /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec\
 | sed -e '/Recommends:/d'\
       -e '/Suggests:/d'\
       -e '/: crypto-policies/d'\
       -e '/BuildRequires: java-17/d'\
       -e '/%package debug/,/^$/d'\
       -e '/# Check system crypto/,/^$/d'\
       -e 's~-specs=\S*-annobin-\w*~~g'\
 > /tmp/java-17-openjdk.spec\
 && rpmspec -D 'dist .el7'\
    -D 'rhel 7'\
    --without slowdebug\
    --without fastdebug\
    --without fresh_libjvm\
    -P /home/mockbuild/rpmbuild/SOURCES/java-17-openjdk-portable.specfile\
 | sed -e '/Recommends:/d'\
       -e '/Suggests:/d'\
       -e '/: crypto-policies/d'\
       -e '/BuildRequires: java-17/d'\
       -e '/%package debug/,/^$/d'\
       -e '/# Check system crypto/,/^$/d'\
       -e 's~-specs=\S*-annobin-\w*~~g'\
       -e 's~mkdir \$~mkdir -p \$~g'\
 > /tmp/java-17-openjdk-portable.spec
# sed修改
## /Recommends:/d;/Suggests:/d: centos7 的 rpm-build 不支持这两个标签
## /: crypto-policies/d: centos7 没有 crypto-policies 包
## /BuildRequires: java-17/d: 使用 java/GA/jdk17.0.2 作为 bootjdk，因此不需要编译依赖 java-17
## /# Check system crypto/,/^$/d: 去掉了 crypto-policies，所以也去掉测试用例
## /%package debug/,/^$/d: centos7 的 rpm-build 默认就有 debuginfo 配置
## s~-specs=\S*-annobin-\w*~~g: centos7 的 redhat-rpm-config 没有 annobin
## --without fresh_libjvm: portable spec 默认会先单独构建一份 libjvm.so，替换掉 bootjdk
##   (17.0.2) 里的 libjvm.so 后再用该 bootjdk 引导构建。但 17.0.21 已移除
##   JVM_IsThreadAlive (JDK-8305425)，17.0.2 的 libjava.so 仍引用
##   JVM_IsThreadAlive@SUNWprivate_1.1，替换后加载报错：
##   "symbol JVM_IsThreadAlive, version SUNWprivate_1.1 not defined in file libjvm.so"。
##   关闭后走 spec 自带的兼容分支，直接用 bootjdk 引导（同主 spec 的做法）。

FROM quay.io/centos/centos:7 AS centos7-env
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
COPY --chown=root:root yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && rm -v /etc/yum.repos.d/CentOS-Sources.repo\
 && yum install -y '@Development Tools' rpmdevtools sudo ca-certificates unzip vim epel-release\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild\
 && sed -e 's/4096/unlimited/' -i /etc/security/limits.d/20-nproc.conf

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
ARG OPENJDK_FILE=java-17-openjdk-17.0.21.1.2-2.2.el9.src.rpm
ARG OPENJDK_FILE_SHA256=893b0638d00bb7bd90b073d3a8a51a80cad73f93b3d59acdcdd067124d5d22fe
COPY sources/${OPENJDK_FILE} /home/mockbuild/sources/
RUN set -x\
 && sha256sum -c <<< "${OPENJDK_FILE_SHA256} /home/mockbuild/sources/${OPENJDK_FILE}"\
 && rpmdev-setuptree\
 && rpm -ivh /home/mockbuild/sources/${OPENJDK_FILE}

COPY --from=spec-generator --chown=mockbuild:mock /tmp/java-17-openjdk.spec /tmp/java-17-openjdk-portable.spec /home/mockbuild/rpmbuild/SPECS/

# 安装依赖
ARG JAVAPACKAGES_FILE=javapackages-filesystem-5.3.0-2.el7.noarch.rpm
ARG TZDATA_JAVA_FILE=tzdata-java-2026f-1.el7.noarch.rpm
ARG CA_CERT_FILE=ca-certificates-2026.2.92_v9.0.319-91.3.el7.noarch.rpm
COPY sources/${JAVAPACKAGES_FILE} sources/${TZDATA_JAVA_FILE} sources/${CA_CERT_FILE} /home/mockbuild/sources/
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sudo yum install -y /home/mockbuild/sources/${JAVAPACKAGES_FILE}\
      /home/mockbuild/sources/${TZDATA_JAVA_FILE}\
      /home/mockbuild/sources/${CA_CERT_FILE}\
 && sudo yum-builddep --disablerepo='centos-sclo-*' -y /home/mockbuild/rpmbuild/SPECS/java-17-openjdk-portable.spec\
 && sudo yum-builddep --disablerepo='centos-sclo-*' -y /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec

# 构建（>30min）
RUN set -x\
 && source /opt/rh/devtoolset-11/enable\
 && rpmbuild -ba /home/mockbuild/rpmbuild/SPECS/java-17-openjdk-portable.spec\
 && sudo yum install -y /home/mockbuild/rpmbuild/RPMS/x86_64/java-17-openjdk-portable-unstripped-*.rpm\
      /home/mockbuild/rpmbuild/RPMS/x86_64/java-17-openjdk-portable-static-libs-*.rpm\
      /home/mockbuild/rpmbuild/RPMS/x86_64/java-17-openjdk-portable-docs-*.rpm\
      /home/mockbuild/rpmbuild/RPMS/x86_64/java-17-openjdk-portable-misc-*.rpm\
 && rpmbuild -ba /home/mockbuild/rpmbuild/SPECS/java-17-openjdk.spec

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
