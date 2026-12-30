# Recorta do cenário os móveis que ficam NA FRENTE de quem senta atrás deles (balcão e mesas com cadeira atrás).
# Cada peça vira um PNG com transparência; o jogo põe no y-sort com a "base" indicada (y do pé do móvel).
# Uso: python3 recorta_moveis.py <pasta do jogo>
import sys, json
from PIL import Image, ImageDraw
G = sys.argv[1]
b = Image.open(G + '/assets/cenarios/escritorio.jpg').convert('RGBA')
# nome: (base_y, [polígonos e retângulos em coordenadas do cenário])
# partes: lista de polígonos (tampo inteiro) ou ('chao', ret) = retângulo sem a cor do chão, ('escuro', ret) = só os pixels escuros (pés da mesa)
MOVEIS = {
 'mesa_1': (578, [[(333,461),(519,461),(531,504),(319,504)], [(410,446),(463,446),(456,488),(398,488)], ('chao',(462,462,526,494)), ('escuro',(319,503,350,580)), ('escuro',(498,503,526,580))]),
 'mesa_2': (727, [[(583,611),(598,591),(700,599),(793,617),(791,633),(705,669),(584,633)], ('chao',(638,573,722,632)), ('chao',(596,566,627,612)), ('chao',(718,618,748,650)), ('escuro',(582,630,604,694)), ('escuro',(720,660,744,730)), ('escuro',(771,626,794,704))]),
 'mesa_5': (887, [[(1261,774),(1441,774),(1461,816),(1244,816)], ('chao',(1333,733,1397,802)), ('chao',(1416,764,1448,804)), ('escuro',(1241,814,1269,890)), ('escuro',(1431,814,1459,890))]),
}
import numpy as np
A = np.array(b.convert('RGB')).astype(int)
CHAO = np.array([245, 205, 155])
out = {}
for nome, (base, partes) in MOVEIS.items():
    m = Image.new('L', b.size, 0); d = ImageDraw.Draw(m)
    for p in partes:
        if isinstance(p, list):
            d.polygon(p, fill=255); continue
        modo, (x0, y0, x1, y1) = p
        reg = A[y0:y1, x0:x1]
        if modo == 'chao':
            keep = np.sqrt(((reg - CHAO) ** 2).sum(2)) > 38
        else:
            keep = reg.sum(2) < 380
        mm = np.array(m); mm[y0:y1, x0:x1] = np.maximum(mm[y0:y1, x0:x1], keep * 255); m = Image.fromarray(mm.astype('uint8')); d = ImageDraw.Draw(m)
    bb = m.getbbox()
    peca = b.crop(bb); peca.putalpha(m.crop(bb))
    peca.save(f'{G}/assets/cenarios/movel_{nome}.png')
    out[nome] = {'x': bb[0], 'y': bb[1], 'base': base}
json.dump(out, open(G + '/data/moveis.json', 'w'), indent=1)
print(out)
