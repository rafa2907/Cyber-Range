<?php
header('Content-Type: text/plain; charset=utf-8');
echo "=== Real Casa de Reserva: Respaldo de Transacciones ===\n";
echo "=== El Accesso queda restringido para personal no autorizado===\n";
echo "tx_id,timestamp,origen,destino,monto,estado,observaciones\n";
echo "TX-90411,2026-12-09T02:00:01Z,CTA-0019283,CTA-0048192,14500.00,COMPLETADA,Liquidacion nocturna SPEI\n";
echo "TX-90412,2026-12-09T02:00:04Z,CTA-0083712,CTA-0011204,3200.50,COMPLETADA,Transferencia interbancaria\n";
echo "TX-90413,2026-12-09T02:01:15Z,ATM-NODO-04,BOVEDA-CENTRAL,85000.00,PENDIENTE,Error cron /etc/cron.d/rcr_tareas - FalloActualizacionDivisas - Revisar cron.d\n";
