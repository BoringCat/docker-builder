FROM quay.io/centos/centos:7 AS centos7-env
SHELL [ "/bin/bash", "-euo", "pipefail", "-c" ]
COPY --chown=root:root yum.repos.d/ /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && yum --disablerepo=epel install -y '@Development Tools' rpmdevtools sudo tzdata unzip wget curl vim epel-release\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild\
 && sed -e 's/4096/unlimited/' -i /etc/security/limits.d/20-nproc.conf\
 && sudo -u mockbuild -i 'rpmdev-setuptree'

ENV LANG=en_US.UTF-8 LC_CTYPE=en_US.UTF-8
USER mockbuild
WORKDIR /home/mockbuild

FROM centos7-env AS builder

COPY sources/ /home/mockbuild/sources/

# 安装源码包
# 补丁说明：
#   - find 的 -type f,l 需要兼容 findutils 4.5（el7）
#   - el7 的 p11-kit 0.23.5 不支持 nss-*-distrust-after 属性，需从信任包中过滤
#   - el7 的 p11-kit 0.23.5 没有 edk2-cacerts 格式，需从 update-ca-trust 中移除
ARG SOURCE_FILE=ca-certificates-2026.2.92_v9.0.319-91.3.el9.src.rpm
ARG SOURCE_FILE_SHA256=d42fa72631d81bd0b636d77eea6431b609c188420d64e56e1a99e2d04e48e689
RUN set -x\
 && sha256sum -c <<< "${SOURCE_FILE_SHA256} /home/mockbuild/sources/${SOURCE_FILE}"\
 && rpm -ivh /home/mockbuild/sources/${SOURCE_FILE}\
 && sed -i /home/mockbuild/rpmbuild/SPECS/ca-certificates.spec\
    -e '/find/s~-type f,l~\\\( -type f -o -type l \\\)~'\
    -e 's~p11-kit-trust >= .*~p11-kit-trust >= 0.23~'\
    -e 's~cat "\$p" >> %{p11_format_bundle}~grep -v "^nss-.*-distrust-after:" "$p" >> %{p11_format_bundle}~'\
 && sed -i /home/mockbuild/rpmbuild/SOURCES/update-ca-trust\
    -e '/--format=edk2-cacerts/d'

# 安装依赖
RUN --mount=type=cache,target=/var/cache,sharing=private set -x\
 && sudo yum-builddep -y /home/mockbuild/rpmbuild/SPECS/ca-certificates.spec

# 构建
RUN set -x\
 && rpmbuild -ba /home/mockbuild/rpmbuild/SPECS/ca-certificates.spec

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
