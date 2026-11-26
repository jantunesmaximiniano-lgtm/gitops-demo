# Exemplo: ciclo de funcionamento GitOps

1. Altere a aplicação em `apps/overlays/dev` ou em `apps/base`.
2. Abra um Pull Request. O workflow executa `scripts/validate.sh`.
3. Após revisão e merge, a Application `gitops-starter-dev` sincroniza a versão
   de `main`; `selfHeal` reverte divergências feitas fora do Git.
4. Promova a alteração para `apps/overlays/prod` em outro Pull Request.
5. A Application de produção não faz sync automático: uma pessoa autorizada
   revisa e inicia o sync no Argo CD após aprovação.

Não altere o cluster com comandos manuais de apply. Corrija a configuração no Git
e deixe o reconciliador aplicar a fonte de verdade.
