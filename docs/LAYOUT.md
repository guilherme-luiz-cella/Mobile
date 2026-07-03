# CarSales — Layout do Aplicativo

App iOS de venda de carros. **SwiftUI + SwiftData**, arquitetura **MVVM**.
Navegação por abas (`TabView`); cada aba faz o CRUD de uma entidade.

---

## 1. Carros (aba principal)

![Tela de Carros](prints/01-cars.png)

Lista de veículos em **grade** (`LazyVGrid`). Cada card mostra foto, marca/modelo,
ano, cor, preço e a situação (`Disponível` / `Vendido`) além do combustível.
Botão **+** no topo abre o formulário modal (`.sheet`) para cadastrar/editar um carro
— com campos de texto, `Toggle` (disponível / ar-condicionado), `Picker` de combustível
e seleção de imagem (`PhotosPicker`). Busca em tempo real filtra a lista conforme digita.

## 2. Clientes

![Tela de Clientes](prints/02-customers.png)

Lista de clientes (`List`) com nome, e-mail e telefone. Clientes **Premium** recebem
selo (estrela + etiqueta `PREMIUM`). Barra de busca no topo filtra em tempo real.
O **+** abre o formulário modal para criar/editar cliente.

## 3. Vendas

![Tela de Vendas](prints/03-sales.png)

Lista de vendas relacionando **cliente + carro**, com data, valor final e status de
pagamento (`Pago` / `Pendente`). Cada venda liga as entidades Carro e Cliente
(relacionamento SwiftData). Busca e formulário modal seguem o mesmo padrão das demais telas.

---

## Padrão comum das telas
- **Abas** (`TabView`): Carros · Clientes · Vendas.
- **Título grande** de navegação em cada aba (`NavigationStack` / `NavigationSplitView`).
- **Busca em tempo real** no topo das listas.
- **Botão +** → formulário modal (`.sheet`) para criar/editar.
- **Toast/Snackbar** confirma ações (salvar/excluir) e mostra erros de validação.
- Dados de exemplo carregados pelo `Seeder` na primeira execução.
