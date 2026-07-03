# CarSales — Trabalho Final Mobile

App iOS de venda de carros. SwiftUI + SwiftData. MVVM.

## Stack
- **SwiftUI** (iOS 17+)
- **SwiftData** (SQLite por baixo) — atende "SQLite ou similar"
- **MVVM** explícito (Models / Repositories / ViewModels / Views)

## Como rodar
```bash
brew install xcodegen        # uma vez
xcodegen                     # gera CarSales.xcodeproj a partir do project.yml
open CarSales.xcodeproj
```
No Xcode: selecionar simulador iOS 17+ e ⌘R.

Para rodar testes: ⌘U.

## Estrutura (MVVM)
```
CarSales/
  CarSalesApp.swift        # entry + ModelContainer
  Models.swift             # @Model: Car, Customer, Sale + enums
  Repositories.swift       # DAO equivalente (CRUD por entidade)
  ViewModels.swift         # @Observable ViewModels (validação + ações)
  Views/
    RootView.swift         # TabView + NavigationSplitView (Flyout)
    CarsView.swift         # list + form modal + busca + delete confirm
    CustomersView.swift
    SalesView.swift
    Components.swift       # Toast/Snackbar
CarSalesTests/
  ValidationTests.swift    # sucesso + falha
```

## Componentes UI exigidos pelo PDF (onde estão)
| Componente | Onde |
|---|---|
| Label (Text) | todas as views |
| EditText (TextField) | `CarFormView`, `CustomerFormView`, `SaleFormView` |
| Button | forms, list rows |
| Checkbox (Toggle) | `CarFormView.isAvailable / hasAirCon`, `CustomerFormView.isPremium`, `SaleFormView.paid` |
| RadioGroup (Picker .segmented) | `CarFormView.fuelType` |
| ImageView (Image + PhotosPicker) | `CarFormView` |
| RecyclerView (List / LazyVGrid) | `CarListView` (Grid), `CustomerListView`, `SaleListView` |
| Toast / Snackbar | `Components.swift` → usado em todos forms |
| Grids (LazyVGrid) | `CarListView` |
| Modal navigation | `.sheet` em forms |
| Flyout | `NavigationSplitView` em `RootView` |
| Navigation pages | `NavigationStack` em cada aba |
| Tabbed pages | `TabView` em `RootView` |

## CRUD
Cada repositório (`CarRepository`, `CustomerRepository`, `SaleRepository`) expõe `create / read / update / delete`. ViewModels chamam repos, Views chamam ViewModels.

## Tabelas
- **Car**: brand, model, year, price, mileage, color, isAvailable, hasAirCon, fuelType, imageData
- **Customer**: name, email, phone, isPremium
- **Sale**: car, customer, date, finalPrice, paid

## Busca em tempo real
`@Query` + filtro `String` nos ViewModels (digitação → atualização imediata).
# Mobile
