"""Gera as fotos ilustradas da carga de demonstração e o script fotos.sql.

Uso (na raiz do repositório):  python3 backend/database/fotos/gerar.py
Requer Pillow. As imagens ficam em backend/database/fotos/ e o SQL em
backend/database/fotos.sql (06-fotos.sql no Compose), com os bytes em base64
decodificados pelo próprio PostgreSQL (decode(..., 'base64')) para BYTEA.

Para usar fotos reais, coloque arquivos <id_animal>-<nome>.jpg ou .png nesta
pasta e rode o script com --somente-sql.
"""
import base64
import sys
from pathlib import Path

PASTA = Path(__file__).resolve().parent
SAIDA_SQL = PASTA.parent / "fotos.sql"

# (id do animal na carga, nome, espécie, cor do pelo, cor do fundo)
ANIMAIS = [
    (1, "pacoca", "cachorro", (196, 140, 82), (255, 214, 170)),
    (2, "amora", "gato", (70, 70, 80), (205, 190, 240)),
    (3, "thor", "cachorro", (226, 190, 120), (170, 215, 240)),
    (5, "bidu", "cachorro", (150, 100, 60), (200, 235, 190)),
    (6, "mel", "cachorro", (214, 150, 70), (255, 232, 160)),
    (7, "fumaca", "gato", (225, 215, 200), (180, 200, 230)),
    (8, "nina", "gato", (245, 240, 235), (250, 200, 215)),
    (9, "frajola", "gato", (40, 40, 45), (255, 225, 180)),
]


def desenhar(especie, pelo, fundo, tamanho=480):
    from PIL import Image, ImageDraw, ImageFilter

    s = tamanho
    img = Image.new("RGB", (s, s), fundo)
    d = ImageDraw.Draw(img)
    # fundo em degradê suave
    for y in range(s):
        f = y / s
        d.line([(0, y), (s, y)], fill=tuple(int(c * (1 - 0.18 * f)) for c in fundo))
    escuro = tuple(max(0, int(c * 0.65)) for c in pelo)
    claro = tuple(min(255, int(c + (255 - c) * 0.55)) for c in pelo)
    cx, cy = s // 2, int(s * 0.56)
    r = int(s * 0.30)

    # sombra
    sombra = Image.new("L", (s, s), 0)
    ImageDraw.Draw(sombra).ellipse([cx - r, cy - r + 18, cx + r, cy + r + 30], fill=90)
    sombra = sombra.filter(ImageFilter.GaussianBlur(18))
    img.paste((0, 0, 0), mask=sombra)
    d = ImageDraw.Draw(img)

    if especie == "gato":
        for lado in (-1, 1):
            base = cx + lado * int(r * 0.62)
            d.polygon([(base - lado * int(r * 0.45), cy - int(r * 0.55)), (base + lado * int(r * 0.25), cy - int(r * 1.35)),
                       (base + lado * int(r * 0.42), cy - int(r * 0.35))], fill=pelo)
            d.polygon([(base - lado * int(r * 0.22), cy - int(r * 0.6)), (base + lado * int(r * 0.2), cy - int(r * 1.12)),
                       (base + lado * int(r * 0.28), cy - int(r * 0.5))], fill=(240, 160, 170))
    else:
        for lado in (-1, 1):
            ex = cx + lado * int(r * 0.92)
            d.ellipse([ex - int(r * 0.32), cy - int(r * 0.85), ex + int(r * 0.32), cy + int(r * 0.45)], fill=escuro)

    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=pelo)
    # focinho
    fy = cy + int(r * 0.32)
    d.ellipse([cx - int(r * 0.48), fy - int(r * 0.30), cx + int(r * 0.48), fy + int(r * 0.36)], fill=claro)
    # olhos
    for lado in (-1, 1):
        ox, oy = cx + lado * int(r * 0.40), cy - int(r * 0.12)
        if especie == "gato":
            d.ellipse([ox - 20, oy - 24, ox + 20, oy + 24], fill=(120, 190, 90))
            d.ellipse([ox - 6, oy - 20, ox + 6, oy + 20], fill=(20, 20, 20))
        else:
            d.ellipse([ox - 17, oy - 17, ox + 17, oy + 17], fill=(35, 25, 20))
        d.ellipse([ox - 2, oy - 12, ox + 8, oy - 2], fill=(255, 255, 255))
    # nariz e boca
    d.polygon([(cx - 16, fy - 10), (cx + 16, fy - 10), (cx, fy + 8)] if especie == "gato" else
              [(cx - 22, fy - 14), (cx + 22, fy - 14), (cx, fy + 10)], fill=(60, 35, 35))
    d.arc([cx - 24, fy, cx, fy + 24], 0, 180, fill=(60, 35, 35), width=4)
    d.arc([cx, fy, cx + 24, fy + 24], 0, 180, fill=(60, 35, 35), width=4)
    if especie == "gato":
        for lado in (-1, 1):
            for k in (-1, 0, 1):
                d.line([(cx + lado * 40, fy + k * 8), (cx + lado * 120, fy + k * 18 - 6)], fill=(250, 250, 250), width=3)
    else:
        d.ellipse([cx - 14, fy + 22, cx + 14, fy + 52], fill=(230, 110, 120))
    return img


def main():
    if "--somente-sql" not in sys.argv:
        for id_animal, nome, especie, pelo, fundo in ANIMAIS:
            desenhar(especie, pelo, fundo).save(PASTA / f"{id_animal}-{nome}.jpg", "JPEG", quality=82, optimize=True)

    linhas = [
        "-- Fotos da carga de demonstração (dado binário em FOTO_ANIMAL).",
        "-- Gerado por backend/database/fotos/gerar.py; executado depois de seed.sql",
        "-- (06-fotos.sql no Compose). Os bytes vão em base64 e o PostgreSQL os",
        "-- converte para BYTEA com decode(); a API devolve os bytes originais.",
        "",
    ]
    arquivos = sorted(p for p in PASTA.iterdir() if p.suffix.lower() in (".jpg", ".jpeg", ".png"))
    for arquivo in arquivos:
        id_animal = int(arquivo.stem.split("-")[0])
        mime = "image/png" if arquivo.suffix.lower() == ".png" else "image/jpeg"
        dados = base64.b64encode(arquivo.read_bytes()).decode()
        partes = [dados[i:i + 100] for i in range(0, len(dados), 100)]
        corpo = "\n".join(f"'{p}'" + (" ||" if i < len(partes) - 1 else "") for i, p in enumerate(partes))
        linhas.append(f"INSERT INTO FOTO_ANIMAL (Id_animal, Dados, Mime, Nome) VALUES ({id_animal}, decode(\n{corpo}, 'base64'), '{mime}', '{arquivo.name}');\n")
    SAIDA_SQL.write_text("\n".join(linhas))
    print(f"{len(arquivos)} fotos -> {SAIDA_SQL}")


if __name__ == "__main__":
    main()
