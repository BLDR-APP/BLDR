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
