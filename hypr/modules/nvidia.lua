-- Only on machines with the Nvidia driver loaded.
local driver = io.open("/proc/driver/nvidia/version")
if not driver then return end
driver:close()

-- Hardware video decoding (libva-nvidia-driver package).
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- Left out on purpose: GBM_BACKEND and __GLX_VENDOR_LIBRARY_NAME.
-- With a single GPU the driver is detected automatically, and forcing them can
-- break Firefox and screen sharing.
