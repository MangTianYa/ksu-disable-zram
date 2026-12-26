#!/system/bin/sh

SKIPUNZIP=0

ui_print "- Installing Disable ZRAM module..."

if [ "$KSU" = "true" ]; then
    ui_print "- Environment: KernelSU ($KSU_VER)"
elif [ "$APATCH" = "true" ]; then
    ui_print "- Environment: APatch ($APATCH_VER)"
else
    ui_print "- Environment: Magisk ($MAGISK_VER)"
fi

# Set executable permissions for module scripts
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/common.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755

ui_print "- Installation complete."
ui_print "- Reboot to disable ZRAM automatically, or tap 'Action' in KernelSU Manager to apply now."
