FROM quay.io/centos/centos:7 AS centos7-env

COPY --chown=root:root yum.repos.d/ /etc/yum.repos.d/

RUN --mount=type=cache,target=/var/cache,sharing=private set -xe\
 && yum --disablerepo=epel install -y '@Development Tools' rpmdevtools sudo tzdata unzip wget curl vim epel-release\
 && groupadd mock\
 && useradd mockbuild -m -G mock\
 && echo "mockbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/mockbuild\
 && sudo -u mockbuild -i 'rpmdev-setuptree'

ENV LANG=en_US.UTF-8 LC_CTYPE=en_US.UTF-8
USER mockbuild
WORKDIR /home/mockbuild

FROM centos7-env AS builder

COPY sources/ /home/mockbuild/sources/

# 安装源码包
ARG SOURCE_FILE=tzdata-2026f-1.el9_9.src.rpm
ARG SOURCE_FILE_SHA256=9854ebf85393e3e112c1a5f133254c0226d802b6e5f82644da481b0997f71ec3
RUN set -xe\
 && sha256sum -c <<< "${SOURCE_FILE_SHA256} /home/mockbuild/sources/${SOURCE_FILE}"\
 && rpm -ivh /home/mockbuild/sources/${SOURCE_FILE}

# 安装依赖
RUN --mount=type=cache,target=/var/cache,sharing=private set -xe\
 && sudo yum-builddep -y ~/rpmbuild/SPECS/tzdata.spec

# 构建
RUN set -xe\
 && rpmbuild -ba ~/rpmbuild/SPECS/tzdata.spec

FROM scratch AS exporter
COPY --from=builder /home/mockbuild/rpmbuild/RPMS /RPMS
COPY --from=builder /home/mockbuild/rpmbuild/SRPMS /SRPMS
