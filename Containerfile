# stable/Dockerfile
#
# Build a Buildah container image from the latest
# stable version of Buildah on the Fedoras Updates System.
# https://bodhi.fedoraproject.org/updates/?search=buildah
# This image can be used to create a secured container
# that runs safely with privileges within the container.
#
FROM fedora:rawhide

# Don't include container-selinux and remove
# directories used by dnf that are just taking
# up space.
RUN dnf -y install dnf-plugins-core
RUN dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
RUN dnf -y install packer terraform
RUN dnf -y install ansible iputils screen vim python3-pip hostname 
RUN dnf -y install openssh-clients
RUN dnf -y install bash make hostname
RUN rm -rf /var/cache /var/log/dnf* /var/log/yum.*

VOLUME ../ /repos

RUN ln -s -f /repos/me/dot/screenrc /root/.screenrc
RUN ln -s -f /repos/me/dot/bashrc /root/.bashrc
RUN ln -s -f /repos/me/dot/vimrc /root/.vimrc
RUN ln -s -f /repos/me/dot/vimrc /root/.vimrc

RUN pip3 install proxmoxer requests

ENTRYPOINT ["bash"]
