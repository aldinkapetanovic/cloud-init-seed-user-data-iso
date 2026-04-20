# geniso

```sh
genisoimage -output seed.iso -volid cidata -joliet -rock user-data meta-data
```

```sh
mkisofs -output seed.iso -volid cidata -joliet -rock user-data meta-data
```

https://fedoraproject.org/cloud/download/

```sh
qemu-img convert -f qcow2 -O vdi Fedora-Cloud-Base-Generic-43-1.6.x86_64.qcow2 Fedora-Cloud-Base-Generic-43-1.6.x86_64.vdi
```
VirtualBox -> ... -> Create VM without VHD

https://cloud-images.ubuntu.com/resolute/current/

[Ubuntu 26.04 LTS (Resolute Raccoon) daily](https://cloud-images.ubuntu.com/resolute/current/)

.OVA

VirtualBox -> File -> Import Appliance


```sh
cd 'C:\Program Files\Oracle\VirtualBox\

.\VBoxManage.exe modifymedium disk "C:\Users\ak\VirtualBox VMs\ubuntu-noble-24.04-cloudimg-20260323\ubuntu-noble-24.04-cloudimg.vdi" --resize 24576
```
