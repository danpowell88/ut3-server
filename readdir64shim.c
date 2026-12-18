/* ut3-bin (2009) is a 32-bit binary built without large-file support. On filesystems that hand out
 * 64-bit inode numbers (XFS, btrfs, FUSE/shfs...) glibc's legacy readdir() and stat() fail with
 * EOVERFLOW, so the server sees no .iwd files. This shim answers them from the 64-bit calls and
 * truncates the inode number (only used for identity, never for lookups). */
#define _GNU_SOURCE
#include <dirent.h>
#include <errno.h>
#include <stdint.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>

struct dirent *readdir(DIR *dir) {
    static struct dirent out;
    struct dirent64 *e = readdir64(dir);
    if (!e) return NULL;
    out.d_ino = (ino_t)(uint32_t)e->d_ino;
    out.d_off = (off_t)e->d_off;
    out.d_reclen = sizeof(out);
    out.d_type = e->d_type;
    strncpy(out.d_name, e->d_name, sizeof(out.d_name) - 1);
    out.d_name[sizeof(out.d_name) - 1] = '\0';
    return &out;
}

static int conv(int rc, const struct stat64 *s, struct stat *o) {
    if (rc != 0) return rc;
    if (s->st_size > 0x7fffffffLL) { errno = EOVERFLOW; return -1; }
    memset(o, 0, sizeof(*o));
    o->st_dev = s->st_dev;
    o->st_ino = (ino_t)(uint32_t)s->st_ino;
    o->st_mode = s->st_mode;
    o->st_nlink = s->st_nlink;
    o->st_uid = s->st_uid;
    o->st_gid = s->st_gid;
    o->st_rdev = s->st_rdev;
    o->st_size = (off_t)s->st_size;
    o->st_blksize = s->st_blksize;
    o->st_blocks = (blkcnt_t)s->st_blocks;
    o->st_atim = s->st_atim;
    o->st_mtim = s->st_mtim;
    o->st_ctim = s->st_ctim;
    return 0;
}

int __xstat(int ver, const char *p, struct stat *o)  { struct stat64 s; (void)ver; return conv(stat64(p, &s), &s, o); }
int __lxstat(int ver, const char *p, struct stat *o) { struct stat64 s; (void)ver; return conv(lstat64(p, &s), &s, o); }
int __fxstat(int ver, int fd, struct stat *o)        { struct stat64 s; (void)ver; return conv(fstat64(fd, &s), &s, o); }
int stat(const char *p, struct stat *o)  { struct stat64 s; return conv(stat64(p, &s), &s, o); }
int lstat(const char *p, struct stat *o) { struct stat64 s; return conv(lstat64(p, &s), &s, o); }
int fstat(int fd, struct stat *o)        { struct stat64 s; return conv(fstat64(fd, &s), &s, o); }
