# Profile & Settings V2 — checklist de QA físico

Validação automatizada ≠ QA físico. Marcar só no aparelho (iPhone; Android
quando aplicável), em pt-BR, EN e IT (IT ainda "Em breve" no seletor).

## Privacidade (042 implantada)
- [ ] Apelido ligado: feed, comentários, busca, perfil social, ranking, CLUB
      (XP, duelos, arena) mostram o apelido para OUTRA conta.
- [ ] Busca pelo nome completo de quem usa apelido não encontra.
- [ ] Foto "privada": outra conta não vê; o dono vê. "Squad": só colega de
      arena ativa vê.
- [ ] "Aparecer no feed" desligado: posts públicos somem do feed de outra
      conta e voltam ao religar; nada é apagado.
- [ ] Ranking público desligado continua tirando do ranking.

## Seguidores / notificações
- [ ] Listas com > 50 itens paginam sem duplicar.
- [ ] Preferências de notificação persistem após reinstalar.
- [ ] Lembrete de treino (09:00 UTC) e hidratação chegam no horário de sempre.
- [ ] Push do CLUB chega após um evento real.

## Streak
- [ ] Sequência correta no dia seguinte à virada de horário de verão
      (aparelho em fuso com DST).

## Integrações
- [ ] WHOOP conecta/desconecta como antes.
- [ ] Garmin mostra "Em breve" até a configuração (GARMIN_SETUP_GUIDE).
- [ ] Polar/COROS/Fitbit "Em breve".
- [ ] Apple Health: checklist de `docs/integrations/APPLE_HEALTH_GUIDE.md`.

## Conta
- [ ] Logout volta ao login e limpa dados em tela.
- [ ] Excluir conta (conta de TESTE): aviso correto pelo canal; senha errada
      → toast; Apple/Google pede o login do provedor; outra conta é recusada.
- [ ] Layout 320 px e texto 1,3× sem overflow em todas as telas acima.

## Plano e Integrações (rev. 1.1)
- [ ] Config › Plano e assinatura abre tela cheia (não sheet) e volta.
- [ ] Conta Free: "BLDR Free", benefícios, "Assinar o BLDR CLUB" abre o paywall.
- [ ] Conta Club (loja): datas reais; "Gerenciar" abre a página da loja.
- [ ] Conta Stripe legada: "Gerenciar" mostra as instruções de cancelamento.
- [ ] Restaurar compras sem assinatura → aviso "Nenhuma assinatura ativa".
- [ ] Config › Integrações: conectados em CONECTADAS; "Wearables" abre a lista.
- [ ] WHOOP: tela universal, "Sincronizar agora" atualiza o horário; desconectar pede confirmação.
- [ ] Garmin antes do portal: "Configuração pendente", sem botão de conectar.
- [ ] Apple Health: "Gerenciar permissões" abre Ajustes; sem "Desconectar".
- [ ] Polar/COROS/Fitbit: "Em breve", não abrem nada.


## Rev. 1.1 — Assinaturas e Apple Health (aparelho físico)

**Assinaturas (sandbox/TestFlight, sem cobrança real)**
- [ ] Free: paywall abre offerings RC (iOS e Android) e compra sandbox libera o CLUB.
- [ ] Assinante RC ativo: tentar assinar de novo mostra "já tem assinatura" e não abre a loja.
- [ ] Assinante Stripe legado ativo: mensagem do site; Plano mostra gerenciamento/cancelamento.
- [ ] Stripe cancelado ainda vigente: acesso mantido; compra bloqueada até o fim do período.
- [ ] Restaurar compras funciona em todos os casos acima.
- [ ] Sem internet: tentar assinar mostra "não foi possível confirmar" e não compra.
- [ ] `/checkout-screen` (Treinos, Nutrição) abre o paywall RC, nunca o formulário Stripe.

**Apple Health (iPhone + Apple Watch)**
- [ ] Folha de permissão do Saúde mostra os textos novos em PT, EN e IT (trocar idioma do aparelho).
- [ ] Permissões antigas continuam (FC ao vivo no treino, kcal na Home, treinos na Comunidade).
- [ ] Gravação de calorias no Saúde segue funcionando.
- [ ] Nenhuma folha nova de permissão aparece ao abrir o app ou as telas.
- [ ] Build de debug: chamar `RequestAppleHealthReadAccess` com um grupo mostra só os tipos do grupo, só leitura.
- [ ] Com e sem Apple Watch: sono, HRV, VO₂ retornam dados ou `hasData: false` sem erro.
- [ ] Negar leitura: retorno é `hasData: false`, sem exibir "negado".
- [ ] Nenhum dado novo aparece no Supabase (tabelas inalteradas).

## Suporte (25/12/2026)

- [x] As 3 opções abrem o sheet com a categoria certa; trocar categoria.
- [x] Enviar sem descrição → erro no campo, nada enviado.
- [x] Anexar captura, ver miniatura, remover.
- [x] Enviar (teste técnico) → toast com protocolo; feedback aparece na Central do Admin com e-mail, categoria e anexo.
- [x] Modo avião → erro, texto e anexo preservados; reenviar funciona.
- [x] Toque duplo no Enviar → um único protocolo.
- [x] Teclado não cobre o campo; 320 pt e texto 1,3 sem overflow; PT/EN/IT.
- [x] Ajuda › e-mail abre o app de e-mail.

Aprovado no QA físico pelo responsável em 26/12/2026.
