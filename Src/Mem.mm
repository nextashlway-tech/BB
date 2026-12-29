#import "Mem.h"
#import <mach/mach.h>
#import <mach/mach_vm.h>
#import <string.h>

bool MemRead(uintptr_t addr, void *out, size_t len) {
    if (!addr || !out || !len) return false;
    vm_size_t got = 0;
    kern_return_t kr = vm_read_overwrite(mach_task_self(),
                                         (vm_address_t)addr,
                                         (vm_size_t)len,
                                         (vm_address_t)out,
                                         &got);
    return kr == KERN_SUCCESS && got == len;
}

bool MemWrite(uintptr_t addr, const void *in, size_t len) {
    if (!addr || !in || !len) return false;

    vm_address_t page = (vm_address_t)(addr & ~(uintptr_t)(vm_page_size - 1));
    vm_size_t span = (vm_size_t)((addr - page) + len);

    vm_protect(mach_task_self(), page, span, false,
               VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);

    kern_return_t kr = vm_write(mach_task_self(),
                                (vm_address_t)addr,
                                (vm_offset_t)in,
                                (mach_msg_type_number_t)len);
    return kr == KERN_SUCCESS;
}
