#define _GNU_SOURCE

#include <sys/syscall.h>
#include <unistd.h>

#ifndef SYS_memfd_create
#error "SYS_memfd_create is not available for this target architecture"
#endif

int memfd_create_compat(const char *name, unsigned int flags)
{
    return (int)syscall(SYS_memfd_create, name, flags);
}
