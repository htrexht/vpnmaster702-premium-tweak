// libVPNMpremium.dylib — VPN Proxy Master 7.0.2 (co.allconnected.vpnmaster) premium unlock
// ObjC-runtime swizzle only (no private headers): every VIP predicate / expiry / level is hooked.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <unistd.h>
#import <stdarg.h>
#import <stdio.h>

static void vlog(const char *fmt, ...) {
    char buf[512];
    va_list ap; va_start(ap, fmt);
    int n = vsnprintf(buf, sizeof(buf), fmt, ap);
    va_end(ap);
    if (n > 0) { write(2, "[VPNM702premium] ", 17); write(2, buf, (size_t)(n < (int)sizeof(buf) ? n : (int)sizeof(buf))); }
}

static void hook_inst(const char *clsName, const char *selName, IMP imp, IMP *outOrig) {
    Class c = objc_getClass(clsName);
    if (!c) { vlog("class %s not found\n", clsName); return; }
    SEL s = sel_registerName(selName);
    Method m = class_getInstanceMethod(c, s);
    if (!m) { vlog("method -[%s %s] not found\n", clsName, selName); return; }
    IMP old = method_setImplementation(m, imp);
    if (outOrig) *outOrig = old;
    vlog("hooked -[%s %s] old=%p\n", clsName, selName, old);
}

static void hook_class(const char *clsName, const char *selName, IMP imp, IMP *outOrig) {
    Class c = objc_getClass(clsName);
    if (!c) { vlog("class %s not found\n", clsName); return; }
    Class meta = object_getClass((id)c);
    SEL s = sel_registerName(selName);
    Method m = class_getInstanceMethod(meta, s);
    if (!m) { vlog("method +[%s %s] not found\n", clsName, selName); return; }
    IMP old = method_setImplementation(m, imp);
    if (outOrig) *outOrig = old;
    vlog("hooked +[%s %s] old=%p\n", clsName, selName, old);
}

// -[VMUser isVIP]
static BOOL h_User_isVIP(id self, SEL _cmd) { return YES; }

// -[VMUser vipInfo] -> never nil
static id (*orig_User_vipInfo)(id, SEL);
static id g_fakeVipInfo;
static id h_User_vipInfo(id self, SEL _cmd) {
    id r = orig_User_vipInfo ? orig_User_vipInfo(self, _cmd) : nil;
    if (r) return r;
    if (!g_fakeVipInfo) {
        Class c = objc_getClass("VMUserVIPInfo");
        if (c) g_fakeVipInfo = ((id(*)(id, SEL))objc_msgSend)((id)c, sel_registerName("new"));
    }
    return g_fakeVipInfo;
}

// -[VMUserVIPInfo ...]
static BOOL h_VipInfo_isVIP(id self, SEL _cmd) { return YES; }
static BOOL h_VipInfo_expiredPassed(id self, SEL _cmd) { return NO; }
static NSUInteger h_VipInfo_vipLevel(id self, SEL _cmd) { return 30; }
static id h_VipInfo_expiredDate(id self, SEL _cmd) { return [NSDate dateWithTimeIntervalSinceNow: 30.0 * 365.0 * 86400.0]; }
static id h_VipInfo_effectiveDate(id self, SEL _cmd) { return [NSDate dateWithTimeIntervalSinceNow: -86400.0]; }
static BOOL h_VipInfo_isTrial(id self, SEL _cmd) { return NO; }
static BOOL h_VipInfo_isAutoRenew(id self, SEL _cmd) { return YES; }

// class-level predicates
static BOOL h_true(id self, SEL _cmd) { return YES; }

__attribute__((constructor))
static void init_premium(void) {
    vlog("init\n");
    hook_inst("VMUser", "isVIP", (IMP)h_User_isVIP, NULL);
    hook_inst("VMUser", "vipInfo", (IMP)h_User_vipInfo, (IMP *)&orig_User_vipInfo);

    hook_inst("VMUserVIPInfo", "isVIP", (IMP)h_VipInfo_isVIP, NULL);
    hook_inst("VMUserVIPInfo", "vipExpiredDatePassed", (IMP)h_VipInfo_expiredPassed, NULL);
    hook_inst("VMUserVIPInfo", "vipLevel", (IMP)h_VipInfo_vipLevel, NULL);
    hook_inst("VMUserVIPInfo", "vipExpiredDate", (IMP)h_VipInfo_expiredDate, NULL);
    hook_inst("VMUserVIPInfo", "vipEffectiveDate", (IMP)h_VipInfo_effectiveDate, NULL);
    hook_inst("VMUserVIPInfo", "isTrial", (IMP)h_VipInfo_isTrial, NULL);
    hook_inst("VMUserVIPInfo", "isAutoRenew", (IMP)h_VipInfo_isAutoRenew, NULL);

    hook_class("VipHelper", "isVIP", (IMP)h_true, NULL);
    hook_class("VMVIPGradeUtils", "isVIP", (IMP)h_true, NULL);
    vlog("done\n");
}
