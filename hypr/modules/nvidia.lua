-- Só em máquinas com o driver da Nvidia carregado.
local driver = io.open("/proc/driver/nvidia/version")
if not driver then return end
driver:close()

-- Decodificação de vídeo por hardware (pacote libva-nvidia-driver).
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- De propósito fora daqui: GBM_BACKEND e __GLX_VENDOR_LIBRARY_NAME.
-- Com uma única GPU o driver é detectado sozinho, e forçá-los pode
-- quebrar Firefox e compartilhamento de tela.
