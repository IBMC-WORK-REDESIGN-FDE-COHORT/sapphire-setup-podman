# Setup of Sapphire FitConnect Private Docker Container Registry 
---

## Introduction


We use a Private Docker Container Registry which will store all the container images of Sapphire FitConnect application repositories.


## Setup the Infrastucture


We use Podman to run the Private Docker Container Registry and an User Interface application for browsing the registry. Nginx acts as the reverse proxy. 

### Run Podman compose file to setup the platform
---

- Run the Podman compose file local-docker-registry.yml 

```
temporal-demo podman-compose -f local-docker-registry.yml up -d

90dc10c5e5c479b463fc0ee2cb6b60e1fda332da9d0f28d84098f5141f84eb63
Resolved "registry" as an alias (/etc/containers/registries.conf.d/000-shortnames.conf)
Trying to pull docker.io/library/registry:2...
Getting image source signatures
Copying blob sha256:ddcb6d98388d2ab9e73e34a33bc0795566eefbdc2be62c3d8e63f8d44d21d6ec
Copying blob sha256:95459497489f07b9d71d294c852a09f9bbf1af51bb35db752a31f6f48935e293
Copying blob sha256:9a6b3f59ebc2e050b970e37757f7a57120b76c52798fcf5aaf1dc6eb8d8e8b47
Copying blob sha256:8bbaad1488a8714e2cc69c2d60095bc20bf1b00df2cbd398f4dc6a36e1abf207
Copying blob sha256:bd39ca3613a666408241996cb540196c3a89d30375c8f12b33b9cd4fd7530e6f
Copying config sha256:33eeff39e0aaabe61ca826fd7502396183462451be0783133e1a8fa944fc7350
Writing manifest to image destination
0a523d476ab0b09789d939f22fcb0c5cefa6d5c1327a2c8f62fc949c9eeb0ac7
Resolving "joxit/docker-registry-ui" using unqualified-search registries (/etc/containers/registries.conf.d/999-podman-machine.conf)
Trying to pull docker.io/joxit/docker-registry-ui:latest...
Getting image source signatures
Copying blob sha256:ceb87b8ac279a84fc99bdc30e7406cf21bf5d5841819fd0e3c8e0c06d867533c
Copying blob sha256:f6b4fb9446345fcad2db26eac181fef6c0a919c8a4fcccd3bea5deb7f6dff67e
Copying blob sha256:a0ef6d8231d0e512c7a0c0f7029bcfb8c77f0848b9cb8ec5373b28991c83415b
Copying blob sha256:9076aaa4fd77085ce5562e9aca2b51ca88baf3fb8e41f8c777d0df14a1ce1085
Copying blob sha256:c0de4eea5b769c1703c4428a21cf0cce5b0a1668738391f1443979bb32cc9bc1
Copying blob sha256:6628835d87d286d4d03f10b2c7f51d00f4556c49b5874947ce02609379069575
Copying blob sha256:f4f04eae8d5eb8a0220a0d542da10f9c55b57a585dea1875cfbb1ee99d4c5a4a
Copying blob sha256:4f4fb700ef54461cfa02571ae0db9a0dc1e0cdb5577484a6d75e68dc38e8acc1
Copying blob sha256:0c6812c6d0e7657bdfec45aaf0e78f57798faae1dc0f17d4a5e5af40c525b1dc
Copying blob sha256:f00587c9d3c48030fb9b888b20e6bbba1bff1e8d4998a8a038f2f3a17826e22d
Copying blob sha256:bdb3c3b1baa29592b8cd55337f8f9a405141c9d3e8b927445a6f4f39386523ea
Copying blob sha256:a1a598c479830d8c058335b386f297dd75cbafcad3657889c12b679e85ffa658
Copying blob sha256:5e928fec9cf724be43d8b70dd71be0a18b677a34458f7dc68271f3de89f47825
Copying config sha256:30845308fa9f48c53a960bb00d2359a9cc31c4c6b49c858336b7e39009bf9402
Writing manifest to image destination
44eb4793b5fb1f63aeb077b523c20f6092831f14037fd11cfc739f6c31fedcf4
Resolved "nginx" as an alias (/etc/containers/registries.conf.d/000-shortnames.conf)
Trying to pull docker.io/library/nginx:alpine...
Getting image source signatures
Copying blob sha256:634f1d1ce0f777ef20ee9c698a3022175abda8611de03efb010559c7c411f23c
Copying blob sha256:a89d14ef5abe21dda8850d86d557cfa12c57a34bdcbe1c782fb851ec0c52b750
Copying blob sha256:d17f077ada118cc762df373ff803592abf2dfa3ddafaa7381e364dd27a88fca7
Copying blob sha256:910c2a6cad6dc66c2058f7ef9d3dbb2dfded05a92d6ba4d7ebfc39fc3f74a1e3
Copying blob sha256:a96b658a00feada62d1fac10d4f49ff5da15023f0e29708ff59127bf7b0e03d2
Copying blob sha256:10cbc192f783597fdf87a6e883b139c1b18228e8ee4313665026137d6a31077d
Copying blob sha256:83fbf849ee89c6ab0fe1aadcf6a85dcc275070854ee1ca76ee88eb24d9f524af
Copying blob sha256:662c8d6f66200adef0cf551c6decc52e200f0a30d11eb042708157398efaeb48
Copying config sha256:7f7dcd27f920b22e980508bd5009b452e3d30b68c1041aa82e98e471d367db03
Writing manifest to image destination
706e41c2dc6267ca619cef03fa4cde909d102ef0ba26a03b149ab21001cf18d2
docker-registry
registry-ui
registry-nginx


```

### Check the containers are running
---

- Check the containers are running

```

podman ps --format "table {{.ID}} {{.Image}} {{.Status}}"
CONTAINER ID  IMAGE                                      STATUS
0a523d476ab0  docker.io/library/registry:2               Up 7 minutes
44eb4793b5fb  docker.io/joxit/docker-registry-ui:latest  Up 7 minutes
706e41c2dc62  docker.io/library/nginx:alpine             Up 7 minutes

```
<img width="961" alt="image" src="https://github.ibm.com/user-attachments/assets/766f0f3d-f36b-4bd8-b1ed-38bb7dfb5647" />

### Sanity test the platform
---

- Check Registry UI is available at http://localhost:80

<img width="895" alt="image" src="https://github.ibm.com/user-attachments/assets/0111552e-6eb2-4933-96f0-1ca229e494c4" />

- Check Registry is available at http://localhost:5001

```
➜  ~ curl http://localhost:5001/v2/
{}%

```

## Configure Podman to use this Registry 
---

### Update the Registry configuration of Podman Machine
---

- Add this snippet to /etc/containers/registries.conf

```
[[registry]]
location = "localhost:5001"
insecure = true
```


```
➜  ~ podman machine ssh podman-machine-sfc
Connecting to vm podman-machine-sfc. To close connection, use `~.` or `exit`
Fedora CoreOS 43.20260316.3.1
Tracker: https://github.com/coreos/fedora-coreos-tracker
Discuss: https://discussion.fedoraproject.org/tag/coreos

root@localhost:~# vi /etc/containers/registries.conf
root@localhost:~#
```
- Verify the addition

```
➜  ~ podman machine ssh podman-machine-sfc
Connecting to vm podman-machine-sfc. To close connection, use `~.` or `exit`
Fedora CoreOS 43.20260316.3.1
Tracker: https://github.com/coreos/fedora-coreos-tracker
Discuss: https://discussion.fedoraproject.org/tag/coreos

Last login: Sun Apr 19 22:31:53 2026 from 192.168.127.1
root@localhost:~# podman info | grep -A 10 registries
registries:
  localhost:5001:
    Blocked: false
    Insecure: true
    Location: localhost:5001
    MirrorByDigestOnly: false
    Mirrors: null
    Prefix: localhost:5001
    PullFromMirror: ""
  search:
  - docker.io

```

### Restart Podman Machine
---

## Test Podman Push & Pull
---

### Test Podman Push
---

```
➜  ~ podman pull  quay.io/podman/hello
Trying to pull quay.io/podman/hello:latest...
Getting image source signatures
Copying blob sha256:1ff9adeff4443b503b304e7aa4c37bb90762947125f4a522b370162a7492ff47
Copying config sha256:83fc7ce1224f5ed3885f6aaec0bb001c0bbb2a308e3250d7408804a720c72a32
Writing manifest to image destination
83fc7ce1224f5ed3885f6aaec0bb001c0bbb2a308e3250d7408804a720c72a32
```

```
podman tag quay.io/podman/hello:latest localhost:5001/podman/hello:latest
➜  ~ podman image ls
REPOSITORY                          TAG         IMAGE ID      CREATED        SIZE
docker.io/library/nginx             alpine      7f7dcd27f920  3 days ago     63 MB
docker.io/library/alpine            latest      2ffb2ff4aab3  3 days ago     8.99 MB
docker.io/joxit/docker-registry-ui  latest      30845308fa9f  2 months ago   23.5 MB
localhost:5001/podman/hello         latest      83fc7ce1224f  23 months ago  580 kB
quay.io/podman/hello                latest      83fc7ce1224f  23 months ago  580 kB
docker.io/library/registry          2           33eeff39e0aa  2 years ago    25.5 MB

```

```
➜  ~ podman push localhost:5001/podman/hello
Getting image source signatures
Copying blob sha256:55f6d36790cbd258a2173e1599268519414f9973696bcfc0f5193c1accee0951
Copying config sha256:83fc7ce1224f5ed3885f6aaec0bb001c0bbb2a308e3250d7408804a720c72a32
Writing manifest to image destination
```

<img width="915" alt="image" src="https://github.ibm.com/user-attachments/assets/dc9f5dbc-5e3a-4bc3-8538-3fa5f02f80a0" />


```
➜  ~ podman image ls
REPOSITORY                          TAG         IMAGE ID      CREATED        SIZE
docker.io/library/nginx             alpine      7f7dcd27f920  3 days ago     63 MB
docker.io/library/alpine            latest      2ffb2ff4aab3  3 days ago     8.99 MB
docker.io/joxit/docker-registry-ui  latest      30845308fa9f  2 months ago   23.5 MB
localhost:5001/podman/hello         latest      83fc7ce1224f  23 months ago  580 kB
quay.io/podman/hello                latest      83fc7ce1224f  23 months ago  580 kB
docker.io/library/registry          2           33eeff39e0aa  2 years ago    25.5 MB
```

### Test Podman Pull
---

```
➜  ~ podman rmi localhost:5001/podman/hello -f
Untagged: localhost:5001/podman/hello:latest

➜  ~ podman image ls
REPOSITORY                          TAG         IMAGE ID      CREATED        SIZE
docker.io/library/nginx             alpine      7f7dcd27f920  3 days ago     63 MB
docker.io/library/alpine            latest      2ffb2ff4aab3  3 days ago     8.99 MB
docker.io/joxit/docker-registry-ui  latest      30845308fa9f  2 months ago   23.5 MB
quay.io/podman/hello                latest      83fc7ce1224f  23 months ago  580 kB
docker.io/library/registry          2           33eeff39e0aa  2 years ago    25.5 MB

➜  ~ podman rmi quay.io/podman/hello -f
Untagged: quay.io/podman/hello:latest
Deleted: 83fc7ce1224f5ed3885f6aaec0bb001c0bbb2a308e3250d7408804a720c72a32

➜  ~ podman image ls
REPOSITORY                          TAG         IMAGE ID      CREATED       SIZE
docker.io/library/nginx             alpine      7f7dcd27f920  3 days ago    63 MB
docker.io/library/alpine            latest      2ffb2ff4aab3  3 days ago    8.99 MB
docker.io/joxit/docker-registry-ui  latest      30845308fa9f  2 months ago  23.5 MB
docker.io/library/registry          2           33eeff39e0aa  2 years ago   25.5 MB

➜  ~ podman run localhost:5001/podman/hello
Trying to pull localhost:5001/podman/hello:latest...
Getting image source signatures
Copying blob sha256:dcdfc2238037f8283f1f9e64d47c7a584358373f3f50b8c66cc343b035d12145
Copying config sha256:83fc7ce1224f5ed3885f6aaec0bb001c0bbb2a308e3250d7408804a720c72a32
Writing manifest to image destination
!... Hello Podman World ...!

         .--"--.
       / -     - \
      / (O)   (O) \
   ~~~| -=(,Y,)=- |
    .---. /`  \   |~~
 ~/  o  o \~~~~.----. ~~
  | =(X)= |~  / (O (O) \
   ~~~~~~~  ~| =(Y_)=-  |
  ~~~~    ~~~|   U      |~~

Project:   https://github.com/containers/podman
Website:   https://podman.io
Desktop:   https://podman-desktop.io
Documents: https://docs.podman.io
YouTube:   https://youtube.com/@Podman
X/Twitter: @Podman_io
Mastodon:  @Podman_io@fosstodon.org

```

