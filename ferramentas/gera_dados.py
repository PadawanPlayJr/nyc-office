import json,os,sys
F=sys.argv[1]; OUT=sys.argv[2]
# pasta -> id da ficha
IDS={'01_NANDO':'leo','02_BETO':'tito','03_MEL':'lia','04_CACA':'duda','05_LARA':'sabrina','06_LUNA':'suzan','07_JOCA':'zeca','08_CLICK':'flash','09_BRUNAO':'max','10_TONHO':'nino','11_TIJOLO':'minecr','12_PIU':'uplayj','13_VIGIA':None,'14_MANECO':'maneco','15_ZEZE':'zeze','16_SOL':'sol'}
NYC='porta_rua'
def m(txt,ponto,seg=2.5,pose='5',leva=None,fala=None): 
    d={'txt':txt,'ponto':ponto,'seg':seg,'pose':pose}
    if leva: d['leva']=leva
    if fala: d['fala']=fala
    return d
def p(txt,ponto,seg=1.5,pose='5',leva=None,fala=None,rua=None,minutos=None):
    d={'txt':txt,'ponto':ponto,'seg':seg,'pose':pose}
    if leva: d['leva']=leva
    if fala: d['fala']=fala
    if rua: d['rua']=rua; d['minutos']=minutos or 40
    return d
def ir(lugar,txt,leva=None,minutos=40):
    return p('Na rua: '+txt,'porta_rua',5,'1',leva=leva,rua=lugar,minutos=minutos)
N,C,J,B,M,L,T,K,BR,LU,V='npc:01_NANDO','npc:04_CACA','npc:07_JOCA','npc:02_BETO','npc:03_MEL','npc:05_LARA','npc:10_TONHO','npc:08_CLICK','npc:09_BRUNAO','npc:06_LUNA','npc:13_VIGIA'
ROTINA=[
 {'titulo':'Café do chefe','passos':[p('Fazer o café na copa','cafe',2,'8',leva='8'),p('Levar o café para o NANDO',N,1,fala='Café na mão, chefe. Quentinho.')]},
 {'titulo':'Correio da manhã','passos':[p('Pegar as cartas na recepção','recepcao',1.5,leva='6'),p('Entregar a carta da CACÁ',C,1,leva='6'),p('Entregar o pacote do JOCA',J,1,leva='6'),p('Entregar a carta do CLICK',K,1)]},
 {'titulo':'Xerox','passos':[p('Pegar o documento com a CACÁ',C,1),p('Tirar as cópias na impressora','impressora',3,leva='6'),p('Deixar as cópias na sala de reunião','reuniao',1)]},
 {'titulo':'Reabastecer a copa','passos':[p('Pegar os mantimentos no depósito da doca','doca',1.5,leva='6'),p('Guardar tudo na copa','cafe',2,'8'),p('Avisar o BETO que a copa está cheia',B,1,fala='Copa cheia, BETO. Deixa biscoito pros outros!')]},
 {'titulo':'Caminhão na doca','passos':[p('Descarregar a caixa 1 do caminhão','portao',1.5,leva='6'),p('Empilhar a caixa 1','doca',1),p('Descarregar a caixa 2 do caminhão','portao',1.5,leva='6'),p('Empilhar a caixa 2','doca',1),p('Chamar o JOCA para conferir',J,1,fala='Caixas na doca, JOCA. Pode conferir.')]},
 {'titulo':'Lixo do fim do dia','passos':[p('Recolher o lixo das mesas','mesa_4',2,leva='6'),p('Separar nas lixeiras','lixeiras',2,leva='6'),p('Pôr o lixo na calçada','porta_rua',1.5)]},
]
RUA=[
 {'titulo':'Saque no banco','passos':[p('Pegar a autorização com a CACÁ',C),ir('Banco em Midtown: fila, saque e conferir o valor','ir ao banco sacar dinheiro'),p('Entregar o dinheiro para a CACÁ',C,1,fala='Contadinho, CACÁ. Pode conferir.')]},
 {'titulo':'Café da galera no Starbucks','passos':[p('Pegar a lista de pedidos com o NANDO',N),ir('Starbucks da esquina: pedir e esperar chamarem os nomes','comprar o café da galera',leva='8'),p('Entregar o chá da LUNA',LU,1,leva='8'),p('Entregar o café grande do BETO',B,1,leva='8'),p('Entregar o energético do BRUNÃO',BR,1,leva='8'),p('Entregar o café do NANDO',N,1)]},
 {'titulo':'Almoço do chefe','passos':[p('Anotar o pedido do NANDO',N),ir('Deli do bairro: o NANDO mudou o pedido no meio do caminho!','buscar o almoço do chefe',leva='6'),p('Entregar o almoço quente',N,1)]},
 {'titulo':'Food truck da galera','passos':[p('Anotar os pedidos com o BETO',B),ir('Food trucks da avenida: hot dog, tacos e halal','buscar comida no food truck',leva='6'),p('Entregar a comida do BETO',B,1,fala='Saiu do forno da rua, BETO!')]},
 {'titulo':'Entrega em Midtown de metrô','passos':[p('Pegar o envelope com o NANDO',N),ir('Metrô até Midtown: entregar o envelope na recepção do cliente','levar o envelope de metrô',minutos=60),p('Avisar o NANDO que entregou',N,1)]},
 {'titulo':'FedEx','passos':[p('Pegar o pacote com o JOCA',J,1.5,leva='6'),ir('FedEx: preencher, pagar e enviar o pacote','enviar o pacote'),p('Entregar o comprovante para a CACÁ',C,1)]},
 {'titulo':'Pagar contas','passos':[p('Pegar as contas com a CACÁ',C),ir('Banco: pagar as contas (uma vence hoje!)','pagar as contas'),p('Entregar os comprovantes para a CACÁ',C,1)]},
 {'titulo':'Cartório (notary)','passos':[p('Pegar o contrato com a CACÁ',C),ir('Notary público: reconhecer a assinatura antes das 17h','ir ao cartório'),p('Devolver o contrato para a CACÁ',C,1)]},
 {'titulo':'Papelaria','passos':[p('Pegar a lista e o dinheiro com a MEL',M),ir('Papelaria: papel, canetas, post-its e toner (o troco tem que bater)','comprar material',leva='6'),p('Entregar o material e o troco para a MEL',M,1)]},
 {'titulo':'Peça de reposição','passos':[p('Pegar a peça quebrada com o TONHO',T),ir('Loja de eletrônicos: achar a peça igual','comprar a peça'),p('Entregar a peça nova para o TONHO',T,1)]},
 {'titulo':'Flores e bolo de aniversário','passos':[p('Pegar a encomenda com a LARA',L),ir('Floricultura e padaria: flores e bolo','comprar flores e bolo',leva='6'),p('Esconder o bolo na copa','cafe',1.5)]},
 {'titulo':'Lavanderia do chefe','passos':[p('Pegar o terno do NANDO',N,1.5,leva='6'),ir('Lavanderia: deixar o terno e pegar o ticket','deixar o terno',minutos=25),ir('Lavanderia: buscar o terno limpo','buscar o terno',leva='6',minutos=25),p('Entregar o terno para o NANDO',N,1)]},
 {'titulo':'Chaveiro','passos':[p('Pegar a chave da guarita com o VIGIA',V),ir('Chaveiro do bairro: fazer 2 cópias','fazer cópias da chave'),p('Devolver as chaves para o VIGIA',V,1)]},
 {'titulo':'Buscar o visitante no metrô','passos':[p('Pegar a descrição do visitante com a MEL',M),ir('Estação de metrô: achar o visitante (ele para pra tirar foto de tudo)','buscar o visitante'),p('Levar o visitante até a sala de reunião','reuniao',1.5)]},
 {'titulo':'Farmácia','passos':[p('Pegar a receita com a LUNA',LU),ir('Farmácia 24h: comprar o remédio certo da receita','ir à farmácia'),p('Entregar o remédio para a LUNA',LU,1)]},
 {'titulo':'Lente no conserto','passos':[p('Pegar o ticket do conserto com o CLICK',K),ir('Loja de fotografia: buscar a lente sem deixar cair','buscar a lente'),p('Entregar a lente para o CLICK',K,1)]},
 {'titulo':'Depósito no Brooklyn','passos':[p('Pegar a nota com o JOCA',J),ir('Depósito no Brooklyn: a caixa é enorme, volta de táxi','buscar a encomenda no Brooklyn',leva='6',minutos=70),p('Deixar a caixa na doca','doca',1.5)]},
 {'titulo':'Presente para um cliente','passos':[p('Pegar a cesta com o BRUNÃO',BR,1.5,leva='6'),ir('Prédio do cliente: entregar a cesta e o cartão antes da reunião','entregar o presente'),p('Avisar o BRUNÃO que entregou',BR,1,fala='Cliente amou a cesta, BRUNÃO.')]},
]

# ZEZÉ: rotina de limpeza + surpresas sorteadas. Regra da Karen (17/12): quem chama a ZEZÉ quando tem sujeira
# ou banheiro muito sujo é o VIGIA ou a SOL.
ZROT=[
 {'titulo':'Carrinho de limpeza','passos':[p('Pegar o carrinho no depósito da doca','doca',1.5,'27',leva='27'),p('Levar o carrinho até os banheiros','banheiro',1,'27')]},
 {'titulo':'Banheiros','passos':[p('Lavar o chão dos banheiros','banheiro',3,'30|31'),p('Colocar a placa de piso molhado','banheiro',1.5,'33')]},
 {'titulo':'Migalhas da copa','passos':[p('Varrer as migalhas da copa','cafe',3,'28|29'),p('Dar bronca no BETO',B,1.5,'35',fala='Oxe, BETO! Migalha de novo?')]},
 {'titulo':'Corredor brilhando','passos':[p('Passar pano no corredor','poltronas',3,'30|31'),p('Colocar a placa de piso molhado','poltronas',1.5,'33')]},
 {'titulo':'Lixo do fim do dia','passos':[p('Recolher o lixo das mesas','mesa_4',2,'34',leva='34'),p('Separar nas lixeiras','lixeiras',2,'34',leva='34'),p('Pôr o saco na calçada','porta_rua',1.5,'34')]},
]
SO='npc:16_SOL'
def chamado(txt,quem=V): return p('Atender o chamado do VIGIA' if quem==V else 'Atender o chamado da SOL (recepção)',quem,1.5,'5',fala=txt)
ZSUR=[
 {'titulo':'Chamado: banheiro muito sujo','passos':[chamado('Pode deixar, já tô indo!'),p('Esfregar o banheiro de novo','banheiro',3,'30|31'),p('Colocar a placa de piso molhado','banheiro',1.5,'33')]},
 {'titulo':'Chamado: café derramado na mesa 4','passos':[chamado('Café derramado? Oxe, quem foi?',SO),p('Limpar o café derramado','mesa_4',2.5,'30|31'),p('Colocar a placa','mesa_4',1,'33')]},
 {'titulo':'Chamado: banheiro sem papel','passos':[chamado('Sem papel? Deixa comigo.',SO),p('Pegar papel no depósito com o carrinho','doca',1.5,'27',leva='27'),p('Repor o papel nos banheiros','banheiro',2,'1')]},
 {'titulo':'Chamado: pisaram no molhado','passos':[chamado('Quem pisou no meu chão?'),p('Dar bronca no BRUNÃO',BR,1.5,'35',fala='Pisa não, menino! Tá molhado!'),p('Passar pano de novo','poltronas',2.5,'30|31')]},
 {'titulo':'Chamado: sala de reunião suja','passos':[chamado('Reunião acabou e sobrou pra mim, né?'),p('Varrer a sala de reunião','reuniao',3,'28|29'),p('Recolher o lixo da sala','reuniao',1.5,'34',leva='34'),p('Levar o saco às lixeiras','lixeiras',1.5,'34')]},
 {'titulo':'Fofoca na copa','passos':[p('Pegar um café','cafe',1.5,'8'),p('Fingir que varre e ouvir a conversa','mesa_redonda',3,'39'),p('Dar conselho para a MEL',M,1.5,'5',fala='Escuta a Zezé, minha filha...')]},
 {'titulo':'Mercado do bairro','passos':[p('Ver o que falta no depósito','doca',1.5,'39'),ir('Mercado do bairro: produto de limpeza e papel (pechinchando)','comprar produto de limpeza'),p('Guardar tudo no carrinho','doca',1.5,'27')]},
]

# MANECO: rotina da doca + extras sorteados (1 a 2 por dia).
MROT=[
 {'titulo':'Abrir a doca','passos':[p('Abrir o portão da doca','portao',2,'23')]},
 {'titulo':'Pausa do cigarro','passos':[p('Esperar o carrinho encher, encostado na calçada','porta_rua',5,'19',fala='Caixa parada não estraga...')]},
 {'titulo':'Carregar o caminhão','passos':[p('Pegar a caixa 1 no chão da doca','doca',1.5,'21',leva='6'),p('Erguer a caixa 1 no caminhão','portao',1.5,'22'),p('Pegar a caixa 2 no chão da doca','doca',1.5,'21',leva='6'),p('Erguer a caixa 2 no caminhão','portao',1.5,'22')]},
 {'titulo':'Carrinho cheio','passos':[p('Pegar o carrinho cheio na doca','doca',1.5,'20',leva='20'),p('Descarregar o carrinho no caminhão','portao',2,'22')]},
 {'titulo':'Liberar o caminhão','passos':[p('Assinar a guia com o JOCA',J,1.5,'5',fala='Assina aí, JOCA. Tá tudo contado.'),p('Liberar o caminhão','portao',2,'23')]},
]
MEXT=[
 {'titulo':'Bronca da ZEZÉ','passos':[p('Ouvir a ZEZÉ reclamar das bitucas','npc:15_ZEZE',1.5,'1',fala='Tá bom, Dona Zezé, eu recolho...'),p('Recolher as bitucas da calçada','porta_rua',2,'21')]},
 {'titulo':'Caminhão atrasado','passos':[p('Esperar o caminhão no portão','portao',4,'19'),p('Avisar o JOCA do atraso',J,1,'5',fala='Caminhão atrasou. Não fui eu.')]},
 {'titulo':'Café na copa','passos':[p('Pegar um café na copa','cafe',2,'8'),p('Fofocar com o BETO',B,1.5,'5',fala='Rapaz, esse caminhão de hoje...')]},
 {'titulo':'Entrega grande no Brooklyn','passos':[p('Pegar a nota com o JOCA',J),ir('Brooklyn: acompanhar uma entrega grande de caminhão','acompanhar a entrega no Brooklyn',minutos=70),p('Entregar o canhoto para a CACÁ',C,1)]},
]

# SOL: recepcionista. Fica a maior parte do tempo sentada na recepção; extras sorteados (2 a 3 por dia).
PI='npc:12_PIU'; ZE='npc:15_ZEZE'
SROT=[
 {'titulo':'Abrir a recepção','passos':[p('Ligar o computador e pôr o headset','recepcao',2.5,'16')]},
 {'titulo':'Telefone tocando','passos':[p('Atender o telefone','recepcao',3,'41',fala='NYC Office, bom dia!'),p('Levar o recado para o NANDO',N,1,fala='Recado da manhã, chefe!')]},
 {'titulo':'Visitante chegou','passos':[p('Receber o visitante na porta','porta_rua',1.5,'1',fala='Bem-vindo ao NYC Office!'),p('Levar o visitante à sala de reunião','reuniao',1.5,'1'),p('Voltar para a recepção','recepcao',1,'16')]},
 {'titulo':'Entregas do dia','passos':[p('Assinar a entrega na recepção','recepcao',2,'16'),p('Chamar o PIU para levar o pacote',PI,1.5,'5',fala='PIU! Pacote pra doca, rapidinho!')]},
 {'titulo':'Fim do expediente','passos':[p('Anotar os recados do dia','recepcao',2.5,'16'),p('Fechar a recepção','recepcao',1.5,'1')]},
]
SEXT=[
 {'titulo':'Chorando do nada','passos':[p('Chorar com um e-mail emocionante','recepcao',3,'42'),p('Retocar o rímel no banheiro','banheiro',2,'1')]},
 {'titulo':'Rindo do nada','passos':[p('Rir sozinha de uma lembrança','recepcao',2.5,'43'),p('Contar a piada para a MEL',M,1.5,'5',fala='Amiga, para tudo!')]},
 {'titulo':'Chamar a ZEZÉ','passos':[p('Ouvir a reclamação do banheiro','banheiro',1.5,'1'),p('Ligar para a ZEZÉ','recepcao',2,'41',fala='Dona Zezé, o banheiro tá um caos!'),p('Avisar a ZEZÉ pessoalmente',ZE,1,'5',fala='Urgente, Dona Zezé!')]},
 {'titulo':'Pausa da dieta','passos':[p('Beber água no bebedouro (meta da dieta)','bebedouro',1.5,'8'),p('Pegar o bacon com batata escondido na geladeira','geladeira',2,'7')]},
 {'titulo':'Fofoca da LARA','passos':[p('Ouvir a fofoca da LARA',L,2,'5',fala='Não acredito! Me conta tudo!'),p('Chorar de emoção na recepção','recepcao',2,'42')]},
 {'titulo':'Bolo de aniversário','passos':[p('Pegar o dinheiro com a CACÁ',C),ir('Confeitaria: buscar o bolo (e uma batata frita na volta)','buscar o bolo de aniversário'),p('Esconder o bolo na copa','cafe',1.5,'1')]},
]

FUN={
'01_NANDO':dict(nome='NANDO',funcao='Chefe (CEO)',posto='mesa_5',cor='#ff8a1f',
  resumo='Fundador da startup. Dá as metas, faz reunião, cobra e motiva a equipe.',
  missoes=[m('Abrir o dia na sala de reunião','reuniao',3,'5'),
           m('Atualizar as metas no quadro branco','quadro',3,'5'),
           m('Cobrar a meta do BRUNÃO','npc:09_BRUNAO',2,'5',fala='Bora bater essa meta hoje!'),
           m('Aprovar o post da TV','sala_tv',2.5,'12'),
           m('NYC: almoço com investidor em Wall Street','porta_rua',1,'1')]),
'02_BETO':dict(nome='BETO',funcao='Compras e caçador de ofertas',posto='mesa_redonda',cor='#1fae6b',
  resumo='Abastece a copa e garimpa as melhores ofertas da cidade.',
  missoes=[m('Ver o que falta na geladeira','geladeira',2.5,'7'),
           m('Anotar a lista de compras no quadro','quadro',2.5,'5'),
           m('Receber a entrega no portão','portao',2,'6',leva='6'),
           m('Guardar as compras na copa','cafe',2,'8'),
           m('NYC: food trucks e Chelsea Market','porta_rua',1,'1')]),
'03_MEL':dict(nome='MEL',funcao='Atendimento online',posto='mesa_2',cor='#b58be0',
  resumo='Responde os clientes pelo site, chat e e-mail com toda a paciência do mundo.',
  missoes=[m('Responder o chat do site','mesa_2',3.5,'16'),
           m('Resolver uma reclamação por e-mail','mesa_2',3,'16'),
           m('Levar água para a CACÁ (ela está estressada)','bebedouro',1.5,'8',leva='8'),
           m('Entregar a água para a CACÁ','npc:04_CACA',1.5,'5',fala='Respira, CACÁ. Toma uma água.'),
           m('Consolar a SOL na recepção','npc:16_SOL',2,'5',fala='Calma, amiga. Vai passar.'),
           m('NYC: buscar um cliente na estação de metrô','porta_rua',1,'1')]),
'04_CACA':dict(nome='CACÁ',funcao='Gerente financeira',posto='mesa_4',cor='#f2b705',
  resumo='Controla vendas, comissões e caixa. Se não está na planilha, não aconteceu.',
  missoes=[m('Conferir as vendas do dia','mesa_4',3.5,'16'),
           m('Imprimir o relatório','impressora',2.5,'5',leva='6'),
           m('Entregar o relatório ao NANDO','npc:01_NANDO',2,'5',fala='Relatório do dia. Leia ANTES de prometer bônus.'),
           m('Reunião de orçamento','reuniao',3,'5'),
           m('NYC: resolver uma pendência no banco','porta_rua',1,'1')]),
'05_LARA':dict(nome='LARA',funcao='RH e eventos',posto='mesa_3',cor='#1e74ff',
  resumo='Cuida das pessoas, das festas e, claro, sabe de tudo que acontece.',
  missoes=[m('Entrevistar um candidato na sala de reunião','reuniao',3,'5'),
           m('Dar um recado para o TONHO','npc:10_TONHO',1.5,'5',fala='Não é fofoca, é atualização!'),
           m('Dar um recado para a MEL','npc:03_MEL',1.5,'5',fala='Você não sabe o que eu ouvi na copa...'),
           m('Preparar a festa na sala da TV','sala_tv',3,'12'),
           m('NYC: buscar o bolo numa padaria do Village','porta_rua',1,'1')]),
'06_LUNA':dict(nome='LUNA',funcao='Plantão da noite',posto='mesa_8',cor='#2b3a67',
  resumo='Cuida de tudo enquanto a cidade dorme. De dia, melhor não falar com ela.',
  missoes=[m('Fazer um chá na copa','cafe',2.5,'8'),
           m('Monitorar os canais no computador','mesa_8',3.5,'16'),
           m('Checar os pedidos da madrugada na TV','sala_tv',2.5,'5'),
           m('Passar o turno para o VIGIA','npc:13_VIGIA',1.5,'5',fala='Tudo calmo. Até a impressora dormiu.'),
           m('NYC: café num diner 24 horas','porta_rua',1,'1')]),
'07_JOCA':dict(nome='JOCA',funcao='Controle de qualidade',posto='mesa_7',cor='#6b7a2a',
  resumo='Confere tudo duas vezes. Confiar é bom, conferir é melhor.',
  missoes=[m('Conferir as caixas na doca','doca',3,'6'),
           m('Pesar uma encomenda na balança','balanca',2.5,'5'),
           m('Checar as ofertas no computador','mesa_7',3,'16'),
           m('Reclamar do preço com o BETO','npc:02_BETO',1.5,'5',fala='Esse preço subiu de novo, BETO!'),
           m('NYC: visitar um fornecedor no Brooklyn','porta_rua',1,'1')]),
'08_CLICK':dict(nome='CLICK',funcao='Fotógrafo de conteúdo',posto='mesa_6',cor='#e86fa0',
  resumo='Fotografa produtos, a equipe e a cidade. Tudo tem um ângulo bom.',
  missoes=[m('Fotografar os produtos na doca','doca',3,'5'),
           m('Foto da equipe nas poltronas','poltronas',2.5,'12'),
           m('Editar as fotos no computador','mesa_6',3.5,'16'),
           m('Mostrar as fotos para o NANDO','npc:01_NANDO',1.5,'5',fala='Olha essa luz... é arte.'),
           m('NYC: ensaio de fotos no Central Park','porta_rua',1,'1')]),
'09_BRUNAO':dict(nome='BRUNÃO',funcao='Vendedor',posto='mesa_1',cor='#1d4ed8',
  resumo='Liga, negocia e fecha venda. Segundo lugar é o primeiro dos perdedores.',
  missoes=[m('Fazer as ligações de venda','mesa_1',3.5,'16'),
           m('Marcar a venda no quadro','quadro',2,'12'),
           m('Desafiar o TONHO no fliperama','arcade',3,'10'),
           m('Contar vantagem para o PIU','npc:12_PIU',1.5,'5',fala='Bati a meta antes do almoço. De novo.'),
           m('NYC: fechar negócio na Times Square','porta_rua',1,'1')]),
'10_TONHO':dict(nome='TONHO',funcao='Suporte de TI',posto='sala_tv',cor='#e53935',
  resumo='Conserta computador, TV e impressora. Tudo é uma fase de videogame.',
  missoes=[m('Consertar a impressora','impressora',3.5,'5'),
           m('Arrumar a TV da sala','sala_tv',3,'10'),
           m('Trocar o notebook da mesa 2','mesa_2',2.5,'6'),
           m('Avisar a CACÁ que a impressora voltou','npc:04_CACA',1.5,'5',fala='Fase concluída! Impressora salva.'),
           m('NYC: comprar peças numa loja de eletrônicos','porta_rua',1,'1')]),
'11_TIJOLO':dict(nome='TIJOLO',funcao='Manutenção',posto='poltronas',cor='#7b4fbf',
  resumo='Conserta, monta e rega tudo. Devagar, mas chega inteiro.',
  missoes=[m('Regar as plantas','plantas',3,'5'),
           m('Consertar a porta do banheiro','banheiro',3.5,'5'),
           m('Montar as caixas na doca','doca',3,'6'),
           m('Arrumar a cama do dormitório','dormitorio',2.5,'5'),
           m('NYC: loja de ferragens no Queens','porta_rua',1,'1')]),
'12_PIU':dict(nome='PIU',funcao='Office boy',posto='porta_rua',cor='#14b8a6',
  resumo='Leva e traz tudo, rápido. Se demorou, já era. Todo dia: 6 tarefas de rotina e de 2 a 4 missões na rua.',
  rotina=ROTINA, rua=RUA, rua_por_dia=[2,4]),
'14_MANECO':dict(nome='MANECO',funcao='Despacho e carregamento',posto='doca',cor='#ff7a1a',
  resumo='Fica fumando na doca até o carrinho encher; aí carrega o caminhão e libera.',
  rotina=MROT,rua=MEXT,rua_por_dia=[1,2]),
'16_SOL':dict(nome='SOL',funcao='Recepcionista',posto='recepcao_cadeira',cor='#e0408a',
  resumo='Telefone, visitas e entregas. Sabe da vida de todo mundo, chora e ri do nada, e chama a ZEZÉ quando suja.',
  rotina=SROT,rua=SEXT,rua_por_dia=[2,3]),
'15_ZEZE':dict(nome='ZEZÉ',funcao='Limpeza',posto='chao',cor='#3ccf9a',
  resumo='Limpa o escritório quando suja e cuida dos banheiros. Quem chama é o VIGIA ou a SOL.',
  rotina=ZROT,rua=ZSUR,rua_por_dia=[2,3]),
'13_VIGIA':dict(nome='VIGIA',funcao='Segurança',posto='guarita',cor='#111111',
  resumo='Faz ronda, cuida da portaria e passa rádio para a central.',
  missoes=[m('Passar rádio na guarita','guarita',2.5,'5'),
           m('Ronda: portão da doca','portao',1.5,'1'),
           m('Ronda: sala da TV','sala_tv',1.5,'1'),
           m('Ronda: dormitório','dormitorio',1.5,'1'),
           m('Conferir a porta da rua','porta_rua',2,'5'),
           m('NYC: ocorrência na calçada','porta_rua',1,'1')]),
}
VIGIA_FRASES={'ocioso':['📻 Central, tudo tranquilo.','👀 Olho em tudo.','🚶 Hora da ronda.'],'chamado':['📻 Copiado, central!']}
out={}
for pasta,info in sorted(FUN.items()):
    i=IDS[pasta]
    fr=VIGIA_FRASES
    ficha={}
    if i:
        d=json.load(open(os.path.join(F,i+'.json')))
        fr=d['frases']; f=d.get('ficha',{})
        ficha={'tipo':f.get('tipo',''),'lema':f.get('lema',''),'idade':f.get('idade',''),'origem':f.get('origem',''),'jeito':d.get('jeito','')}
    info=dict(info); info['pasta']=pasta; info['ficha']=ficha
    info['frases']={k:fr.get(k,[]) for k in ['ocioso','sede','fome','comendo','satisfeito','banheiro1','aliviado','chamado'] if fr.get(k)}
    out[pasta]=info
json.dump(out,open(OUT,'w'),ensure_ascii=False,indent=1)
print(len(out))
