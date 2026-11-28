#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando modulo #10: Practica didactica de limites de arreglo en C..."

mkdir -p /opt/rcr_bin

cat << 'EOF' > /opt/rcr_bin/validador_lote.c
#include <stdio.h>
#include <string.h>

/* Practica academica (CWE-120):
 * En esta estructura, 'referencia' mide 16 caracteres y justo enseguida
 * se ubica el campo 'sello' (inicializado en "STD0").
 */
struct RegistroLote {
    char referencia[16];
    char sello[8];
};

int main(int argc, char *argv[]) {
    struct RegistroLote reg;
    memset(&reg, 0, sizeof(reg));
    strncpy(reg.sello, "STD0", 4);

    if (argc < 2) {
        printf("Validador de Lotes RCR (v1.2)\n");
        printf("Uso: %s <referencia_16_caracteres>\n", argv[0]);
        printf("Nota: codigo fuente disponible en /opt/rcr_bin/validador_lote.c\n");
        return 1;
    }

    strcpy(reg.referencia, argv[1]);

    printf("Referencia (16 max): %.16s\n", reg.referencia);
    printf("Sello en memoria   : %.4s (esperado para lote especial: RCR1)\n", reg.sello);

    if (strncmp(reg.sello, "RCR1", 4) == 0) {
        printf("[OK] Sello RCR1 verificado en estructura contigua.\n");
        printf("[AUDIT] Codigo de verificacion: RCR-AUDIT-10-3309\n");
    } else if (strncmp(reg.sello, "STD0", 4) != 0) {
        printf("[AVISO] El campo vecino cambio a '%.4s', pero no coincide con 'RCR1'.\n", reg.sello);
    } else {
        printf("[INFO] Operacion ordinaria (sello STD0 intacto).\n");
    }
    return 0;
}
EOF

gcc -O0 -fno-stack-protector /opt/rcr_bin/validador_lote.c -o /opt/rcr_bin/validador_lote
chmod 755 /opt/rcr_bin/validador_lote
chmod 644 /opt/rcr_bin/validador_lote.c
