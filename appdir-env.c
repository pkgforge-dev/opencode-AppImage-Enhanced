/*
 * Upstream removes APPDIR from the environment it gives the sidecar, but
 * anylinux.so uses getenv("APPDIR") to detect external child processes and
 * strip the bundled LD_LIBRARY_PATH/LD_PRELOAD from them. Return the AppDir
 * when APPDIR is missing so host tools are launched with the host libc.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *(*real_getenv)(const char *);
static char appdir[PATH_MAX];
static int ready;
static int resolving;

static void resolve_appdir(void) {
	if (ready || resolving)
		return;
	resolving = 1;
	if (!real_getenv)
		real_getenv = dlsym(RTLD_NEXT, "getenv");
	if (real_getenv) {
		const char *v = real_getenv("APPDIR");
		if (!v || !*v)
			v = real_getenv("SHARUN_DIR");
		if (v && *v)
			snprintf(appdir, sizeof appdir, "%s", v);
	}
	if (!appdir[0]) {
		Dl_info info;
		if (dladdr((void *)&resolve_appdir, &info) && info.dli_fname) {
			char self[PATH_MAX];
			if (realpath(info.dli_fname, self)) {
				char *slash = strrchr(self, '/');
				if (slash) *slash = '\0'; /* .../lib */
				slash = strrchr(self, '/');
				if (slash) *slash = '\0'; /* AppDir */
				snprintf(appdir, sizeof appdir, "%s", self);
			}
		}
	}
	resolving = 0;
	ready = 1;
}

__attribute__((constructor))
static void init(void) {
	resolve_appdir();
}

char *getenv(const char *name) {
	if (!real_getenv)
		resolve_appdir();
	char *value = real_getenv ? real_getenv(name) : NULL;
	if (!value && name[0] == 'A' && strcmp(name, "APPDIR") == 0) {
		if (!ready)
			resolve_appdir();
		if (appdir[0])
			return appdir;
	}
	return value;
}
