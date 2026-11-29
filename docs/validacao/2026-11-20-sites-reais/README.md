# Validação com sites reais (20/11/2026)

> **Registro histórico: as notas abaixo não são as da versão atual.** Elas foram geradas em 20/11/2026, com a regra de nota da branch `chore/atualizar-dependencias`, que não foi adotada na junção com a `melhorias-tcc`. Prints, PDFs e arquivos JSON desta pasta refletem aquela execução. Em especial, o limite da letra em C por baixa cobertura (nota ⁴) não vale na versão atual. A regra em vigor está em [metodologia.md](../../metodologia.md).
>
> Resultados conferidos em 28/11/2026 com o código atual (simples / avançada): nubank.com.br B 89 / B 89; serpro.gov.br B 88 / B 88; agenciatrinity.com D 50 / D 48; política da Trinity C 69 / C 64; httpforever.com E 0 / E 0; itau.com.br sem nota (HTTP 403 nas duas). Os demais sites não foram analisados de novo.
>
> Cada resultado descreve apenas os sinais observados na data da coleta. Não é avaliação jurídica nem afirma que alguma empresa descumpre a LGPD.

Execução com `tools/validar_sites_reais.py`, que usa a aplicação real com histórico temporário e preenche o formulário pelo Edge. Ambiente: Windows 11, Python 3.12, Edge 157, dependências da branch `chore/atualizar-dependencias`.

Os grupos refletem a **expectativa antes do teste**, não um julgamento da ferramenta:

- **alta:** empresas e órgãos com programa de privacidade público.
- **baixa:** sites reais e propositalmente simples, sem política, aviso nem formulários.

A nota mede sinais observáveis e não certifica conformidade com a LGPD.

## Resultado final — rubrica observaveis-2.0 ([rubrica-2.0/](rubrica-2.0/resultados.json))

Executado com o código final da branch (commit `16ba015`). Com a nova rubrica, toda coleta concluída recebe nota de A a E.

| Grupo | Site | Simples | Avançada |
|---|---|---|---|
| alta | natura.com.br | E · 12 ¹ | **A · 100** |
| alta | nubank.com.br | **B · 89** | **B · 89** |
| alta | serpro.gov.br | **B · 88** | **B · 88** |
| alta | itau.com.br | D · 56 | D · 56 ² |
| alta | mercadolivre.com.br | D · 56 | D · 56 ² |
| alta | magazineluiza.com.br | sem nota ³ | sem nota ³ |
| Trinity | agenciatrinity.com/politica-de-privacidade/ | C · 69 | C · 61 |
| Trinity | agenciatrinity.com (página inicial) | E · 11 | E · 10 |
| baixa | lite.cnn.com | C · 100 ⁴ | C · 100 ⁴ |
| baixa | berkshirehathaway.com, paulgraham.com, danluu.com | E · 12 | E · 12 |
| sem HTTPS | httpforever.com, info.cern.ch | **E · 0** | **E · 0** |

1. A Natura monta a página por JavaScript. A análise simples não vê o link da política e a página cai para E. Nesses sites, só a avançada é representativa.
2. O navegador recebeu HTTP 403. A ferramenta recorreu à análise simples e registrou isso no relatório.
3. O site bloqueia as duas formas de coleta (HTTP 403). Sem nada observado, não há base para nota.
4. A política está em outro domínio (cnn.com), que a ferramenta não consulta. Com só 20% de cobertura, a letra fica limitada a C.

**Trinity:** a página inicial não tem link para a política, e o banner só oferece "Aceitar e fechar", por isso o E. A política existe, mas é o modelo padrão do WordPress (ainda com os trechos "Texto sugerido:"). Ela cobre coleta, compartilhamento, retenção e direitos, mas não fala de finalidades, controlador ou canal de contato do encarregado, nem de bases legais, por isso o C.

## Primeira rodada (rubrica observaveis-1.0)

| Grupo | Site | Simples | Avançada | Cookies antes da interação (avançada) |
|---|---|---|---|---|
| alta | nubank.com.br | B · 89 · cob. 90% | B · 89 · cob. 90% | 25 (sem banner) |
| alta | serpro.gov.br | B · 88 · cob. 80% | B · 88 · cob. 80% | 0 |
| alta | natura.com.br | — · cob. 20% | A · 100 · cob. 80% | 29 (sem banner detectado) |
| alta | itau.com.br | D · 56 · cob. 80% | erro: HTTP 403 | — |
| alta | mercadolivre.com.br | D · 56 · cob. 80% | erro: HTTP 403 | — |
| alta | magazineluiza.com.br | erro: HTTP 403 | erro: HTTP 403 | — |
| baixa | info.cern.ch | — · cob. 20% | — · cob. 20% | 0 |
| baixa | berkshirehathaway.com | — · cob. 20% | — · cob. 20% | 2 |
| baixa | paulgraham.com | — · cob. 20% | — · cob. 20% | 0 |
| baixa | danluu.com | — · cob. 20% | — · cob. 20% | 0 |
| baixa | lite.cnn.com | erro: TLS | — · cob. 20% (texto da política não lido) | 4 |

"—" significa que não houve nota, porque a cobertura ficou abaixo de 60%. [resultados.json](resultados.json) traz cada verificação. Para cada site e modalidade há print do resultado (`*.png`), PDF (`*.pdf`) e, na avançada, a captura feita pela aplicação (`*-captura.png`).

## Achados

### Falhas técnicas

1. **TLS na análise simples (lite.cnn.com).** `security.py` usa `ssl.create_default_context()`, que no Windows depende do repositório local de certificados. Esse repositório pode ainda não ter a raiz que o site usa. Com o pacote `certifi`, que já está instalado, a mesma conexão é validada.
2. **Bloqueio do navegador automatizado (Itaú, Mercado Livre, Magalu).** O modo headless se identifica como `HeadlessChrome`, e esses sites respondem com HTTP 403. A análise simples funcionou nos dois primeiros. A mensagem exibida ("não retornou uma página HTML com resposta HTTP de sucesso") não informa o código nem a causa provável. A ferramenta não deve disfarçar o navegador para contornar o bloqueio.
3. **Captura de tela descartada sem aviso (Nubank).** PNGs acima de 1 MB são substituídos por vazio em `browser_worker.py`, e o relatório diz "Sem captura de tela nesta análise".

### Correções aplicadas e revalidação

As três falhas técnicas foram corrigidas, com testes novos (a suíte passou de 40 para 43). Os sites afetados foram analisados de novo, e os resultados estão em [apos-correcoes/](apos-correcoes/resultados.json):

| Falha | Correção | Resultado após a correção |
|---|---|---|
| TLS no Windows | `security.tls_context()` usa as raízes do `certifi` com validação completa | lite.cnn.com simples: HTTPS identificado e política encontrada (antes: erro de TLS) |
| 403 sem explicação | `browser_worker.navigation_error()` informa o código HTTP e sugere a análise simples | Itaú, Mercado Livre e Magalu mostram "O site respondeu com HTTP 403 ao navegador automatizado…" ([print](apos-correcoes/alta-itau-com-br-avancada.png)) |
| Captura descartada | `browser_worker.fit_screenshot()` reduz a imagem até 1 MB em vez de descartá-la | Nubank: captura de 164 KB ([captura](apos-correcoes/alta-nubank-com-br-avancada-captura.png)); antes não havia captura |

O bloqueio em si continua: a ferramenta não disfarça o navegador automatizado.

### Agência Trinity e sites sem HTTPS ([trinity-e-sem-https/](trinity-e-sem-https/resultados.json))

| Site | Simples | Avançada | Observações |
|---|---|---|---|
| agenciatrinity.com | — · cob. 30% | — · cob. 40% | HTTPS ✓; banner ✓ (só na avançada, porque é inserido por JavaScript); formulário ✓; **nenhum link para a política**; banner sem opção de rejeitar ou configurar; 12 cookies antes da interação |
| agenciatrinity.com/politica-de-privacidade/ | — · cob. 20% | — · cob. 30% | A política existe, mas nenhuma página aponta para ela, e a ferramenta só lê políticas encontradas por link |
| httpforever.com (só HTTP) | — · cob. 20% | — · cob. 20% | HTTPS ✗ identificado corretamente |
| info.cern.ch (só HTTP) | — · cob. 20% | — · cob. 20% | HTTPS ✗ identificado corretamente |

Falhas encontradas e corrigidas nesta rodada:

- **A coleta só tentava o primeiro IP.** Se o primeiro endereço resolvido não respondesse (por exemplo, um IPv4 inacessível), tanto a análise simples quanto o proxy da avançada desistiam. Agora os demais endereços validados são tentados.
- **O proxy devolvia 403 quando não conseguia conectar.** Isso fazia a mensagem nova atribuir ao site um "bloqueio" que não existiu. Agora a falha de conexão vira 502 ("o navegador não conseguiu se conectar"), e o 403 fica restrito a destinos proibidos.
- **O Edge convertia `http://` em `https://` sozinho.** Sites só-HTTP falhavam na avançada. O recurso agora fica desligado, para o diagnóstico observar o protocolo que o site realmente serve.

O neverssl.com foi descartado: no momento do teste ele não respondia nem pelo `curl`, nem em IPv4 nem em IPv6.

**Por que não há nota:** as coletas funcionaram, mas, sem link de política, os 7 temas da política (50 dos 100 pontos) não são avaliados, e a cobertura fica abaixo dos 60% exigidos. Para a Trinity e os sites só-HTTP receberem nota, a rubrica precisa mudar (ver item 4 abaixo).

### Rubrica e método

4. **Sites sem política nunca recebem nota baixa.** Sem política, os 7 temas da política não são avaliados, a cobertura fica em 20% e o resultado é "—" em vez de D/E. Os cinco sites do grupo "baixa" terminaram todos sem nota.
5. **Cookies antes do consentimento não pesam na nota.** O Nubank definiu 25 cookies, incluindo Google Analytics, Meta e Microsoft Clarity, sem banner identificado, e mesmo assim recebeu B 89. A categoria Cookies ficou "—", sem pontos avaliados.
6. **A análise simples erra em sites montados por JavaScript (Natura).** O resultado foi "—" na simples e A 100 na avançada. Isso é esperado e está documentado, mas mostra que, nesses sites, só a avançada é representativa.

O histórico da aplicação do usuário não foi usado; cada execução usou um banco temporário.
