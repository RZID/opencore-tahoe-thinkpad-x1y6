// Set the ThinkPad DYTC thermal profile through ReYogaSMC's ControlRequest.
// Usage: set_thermal [1|2|3]  1=Quiet, 2=Balanced, 3=Performance
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int mode = argc > 1 ? atoi(argv[1]) : 3;
    if (mode < 1 || mode > 3) {
        fprintf(stderr, "usage: %s [1|2|3]\n", argv[0]);
        return 2;
    }
    io_service_t svc = IOServiceGetMatchingService(kIOMasterPortDefault,
                                                   IOServiceMatching("ThinkVPC"));
    if (!svc) {
        fprintf(stderr, "ThinkVPC not found\n");
        return 1;
    }
    CFMutableDictionaryRef req = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks,
        &kCFTypeDictionaryValueCallBacks);
    CFStringRef prop = CFStringCreateWithCString(kCFAllocatorDefault,
                                                 "SmartFanMode",
                                                 kCFStringEncodingUTF8);
    CFStringRef rid = CFStringCreateWithCString(kCFAllocatorDefault,
                                                "opencore-x1y6-perf",
                                                kCFStringEncodingUTF8);
    CFNumberRef num = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &mode);
    CFDictionarySetValue(req, CFSTR("Property"), prop);
    CFDictionarySetValue(req, CFSTR("Value"), num);
    CFDictionarySetValue(req, CFSTR("RequestID"), rid);
    kern_return_t kr = IORegistryEntrySetCFProperty(svc, CFSTR("ControlRequest"), req);
    printf("set SmartFanMode=%d kr=0x%08x\n", mode, kr);
    CFRelease(prop);
    CFRelease(rid);
    CFRelease(num);
    CFRelease(req);
    IOObjectRelease(svc);
    return kr == KERN_SUCCESS ? 0 : 1;
}
