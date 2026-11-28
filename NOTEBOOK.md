# Preparar o notebook da apresentação

Faça isso **alguns dias antes**, no notebook que será usado, com internet.

A versão da apresentação está na branch `melhorias-tcc`. Se ela for juntada à `main` (PR 1), mantenha a branch ou clone sem o `--branch`.

## Opção A: pedir para o Claude

Abra o Claude Code no notebook e cole:

> Clone a branch melhorias-tcc de https://github.com/Otavio67/AuditaLGPD.git, leia o NOTEBOOK.md e prepare este notebook para a minha apresentação do TCC. As chaves eu mesmo digito.

## Opção B: fazer manualmente

1. Instale o Git, se ainda não tiver, e depois feche e abra o terminal:

```powershell
winget install --id Git.Git --exact
```

2. Baixe o projeto:

```powershell
git clone --branch melhorias-tcc https://github.com/Otavio67/AuditaLGPD.git
```

3. Abra a pasta `AuditaLGPD` e dê dois cliques em **`configurar-notebook.cmd`**. Ele instala Python, cloudflared e ngrok (pelo winget), cria o ambiente, instala as bibliotecas, roda os testes e pede os dados do ngrok. O Windows pode pedir permissão para instalar. No fim, ele lista o que ficou pendente. Pode rodar de novo quantas vezes quiser.

Para atualizar um notebook já preparado:

```powershell
git pull
```

Depois, rode o `configurar-notebook.cmd` outra vez.

## Chaves: o que ter em mãos

**Nenhuma chave está no GitHub, e nenhuma deve ser colocada lá.** O repositório é público, e mesmo um repositório privado não é lugar para guardar chaves: elas ficam no histórico e vão junto com qualquer cópia.

| O que | Onde pegar | Onde fica no notebook |
|---|---|---|
| Token do ngrok | [dashboard.ngrok.com](https://dashboard.ngrok.com) → *Your Authtoken* | Configuração do ngrok no seu usuário do Windows |
| Domínio fixo do ngrok | dashboard.ngrok.com → *Domains* | Variável de usuário `NGROK_DOMAIN` |
| Chave do Gemini | [aistudio.google.com/apikey](https://aistudio.google.com/apikey) | Só na memória, enquanto o app roda |

Você pode entrar nesses dois sites pelo próprio notebook na hora de configurar. Se preferir guardar uma cópia, use um gerenciador de senhas. Não use arquivo de texto, e-mail, conversa nem o repositório.

Se o notebook não for seu, depois da apresentação revogue a chave do Gemini, troque o token do ngrok no painel e apague a variável `NGROK_DOMAIN`.

## No dia da apresentação

1. Ligue o notebook na tomada e desative a suspensão automática.
2. Dê dois cliques em **`apresentar.cmd`**.
3. Defina o código de acesso (Enter gera um) e cole a chave do Gemini (a digitação não aparece; Enter roda sem IA).
4. Envie à banca o link, ou o QR code que abre sozinho, junto com o código.
5. Deixe a janela aberta. `Ctrl+C` encerra tudo.

No plano gratuito do ngrok, o visitante vê primeiro uma página de aviso e precisa clicar em *Visit Site*. Sem o token ou o domínio, o script usa o Cloudflare, com um link diferente a cada execução. Mais detalhes em [docs/demonstracao-temporaria.md](docs/demonstracao-temporaria.md).

## Ensaio (recomendado na véspera)

- Rode o `apresentar.cmd` e abra o link **pelo celular, usando a rede móvel**.
- Faça uma análise simples e uma avançada e baixe o PDF.
- Teste a rede do local, se puder. Algumas redes de faculdade bloqueiam túneis; leve o 4G do celular como reserva.
- A cota gratuita do Gemini é limitada: evite gastá-la pouco antes da apresentação.
- **Plano B sem internet:** o `iniciar.cmd` abre o app só no notebook, e a página de demonstração (`/demonstracao`) e o PDF funcionam offline.
