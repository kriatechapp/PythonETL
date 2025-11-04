# etl_speedtest.py
# Gera 900.000 registros, aplica transformação e atualiza arquivo de progresso.
# Uso: python etl_speedtest.py output.json progress.txt

import json
import sys
import time
import random
import os

def main():
    output_file = sys.argv[1] if len(sys.argv) > 1 else "output.json"
    progress_file = sys.argv[2] if len(sys.argv) > 2 else "progress.txt"

    start = time.time()

    total = 900_000
    # Processamento por lotes para reduzir uso de memória peak, e permitir progresso.
    batch = 90_000  # 10% por lote
    processed = 0

    # Simular geração e transformação sem manter tudo na memória
    # Vamos apenas simular custo computacional e atualizar progresso.
    for b in range(0, total, batch):
        # Simula trabalho em lote
        for i in range(b, min(b+batch, total)):
            # operação leve: calc salário e idade
            _ = (i, f"Pessoa_{i}", random.randint(18,70), round(random.uniform(1200,15000)*1.1,2))
        processed += min(batch, total - b)
        percent = int((processed / total) * 100)
        try:
            with open(progress_file, "w", encoding="utf-8") as pf:
                pf.write(str(percent))
        except Exception:
            pass
        # opcional: pequena pausa simulando I/O (remova em teste real)
        # time.sleep(0.01)

    end = time.time()

    summary = {
        "total": total,
        "tempo_python": f"{(end - start):.2f}"
    }

    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    # limpa progresso para 100%
    try:
        with open(progress_file, "w", encoding="utf-8") as pf:
            pf.write("100")
    except Exception:
        pass

if __name__ == '__main__':
    main()
