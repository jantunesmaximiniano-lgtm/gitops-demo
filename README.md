# GitOps starter

Repositorio de exemplo para gerir aplicações Kubernetes e infraestrutura como código.
O Git é a fonte única da verdade: alterações são propostas por Pull Request e
reconciliadas pelo Argo CD. Não aplique manifests manualmente com `kubectl apply`
nem execute `terraform apply` ou `terraform destroy` sem um processo aprovado.

## Estrutura

- `apps/base` e `apps/overlays/{dev,prod}`: aplicação Kubernetes com Kustomize.
- `kustomization.yaml` e `clusters/root-application.yaml`: bootstrap GitOps que
  registra o AppProject e as Applications de ambiente no Argo CD.
- `clusters/{dev,prod}`: Applications do Argo CD para cada ambiente.
- `platform/argocd`: configuração inicial do projeto Argo CD.
- `terraform/modules` e `terraform/environments/{dev,prod}`: módulo e configurações Terraform.
- `policies`: políticas Kyverno para padrões básicos de Deployment.
- `examples/funcionamento-gitops`: exemplo do ciclo de reconciliação.
- `scripts/validate.sh`: validação local de manifests e Terraform.

## Fluxo de trabalho

1. Crie uma branch e abra um Pull Request; nunca trabalhe diretamente na `main`.
2. Faça mudanças em `dev`, valide e aguarde os checks e a revisão.
3. Promova a alteração para `prod` por Pull Request. Produção exige aprovação humana;
   a Application de produção não tem sincronização automática.
4. Após a aprovação, o Argo CD reconcilia o estado declarado no Git. Em `dev`,
   `sync` e `selfHeal` mantêm o cluster alinhado com o repositório.

Use commits no padrão Conventional Commits, por exemplo `feat(apps): add catalog`.
Configure proteção da branch `main` para exigir Pull Request, checks aprovados e
revisão dos Code Owners. Ajuste `.github/CODEOWNERS` para apontar à equipe real
que aprova mudanças em produção.
Não inclua credenciais ou segredos no repositório: use Secret Manager/External
Secrets ou referências a mecanismos de secrets apropriados ao ambiente. Os nomes
de bucket `change-me` são placeholders que devem ser substituídos antes do uso.

## Pré-requisitos e validação

Requer `kubectl` com suporte a Kustomize e Terraform instalado.

```sh
./scripts/validate.sh
```

O script renderiza os overlays e executa `terraform fmt`, `init -backend=false`
e `validate` nos dois ambientes. Não faz deploy nem altera infraestrutura remota.

## Terraform

O exemplo cria um bucket S3 versionado, com criptografia e bloqueio de acesso
público. Configure as credenciais fora do Git e substitua os nomes placeholder
antes de qualquer uso real. Configure também um backend remoto com controle de
acesso e locking antes de usar Terraform em equipe. O workflow de CI apenas valida
o código: não executa `plan`, `apply` ou `destroy`.

## Limitações do starter

Instale/configure Argo CD e Kyverno no cluster por um processo controlado. Antes
do bootstrap, confirme que a URL do repositório em `clusters/root-application.yaml`,
nas Applications de ambiente e em `platform/argocd/project.yaml` está acessível
pelo Argo CD. Crie uma única vez a Application `gitops-root` pela interface ou CLI
do Argo CD, apontando para a raiz (`.`) deste repositório. Após o bootstrap, ela
reconcilia os manifests do projeto e das Applications. Não use `kubectl apply`.

A sincronização do app de produção continua manual; o bootstrap automatiza apenas
a configuração do Argo CD e o registro das Applications. A política Kyverno deve
ser revisada e aplicada pelo pipeline/plataforma responsável.
