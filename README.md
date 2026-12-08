# MeuAppImpressora 

MVP *Offline-First* desenvolvido em **Flutter (Dart)** com banco de dados local **SQLite 3** e impressão térmica via Bluetooth (**ESC/POS — 58 mm**) para agilizar a pesagem, cotação de lotes e emissão de comprovantes no balcão da **Metal Nobre Reciclagem** (Taguatinga — DF).

## Arquitetura e Stack Tecnológica
- **Arquitetura:** Monolítica em Camadas (*Presentation*, *Domain/Service*, *Data/Repository*)
- **Framework Mobile:** Flutter (Dart)
- **Persistência Local:** SQLite 3 (`orcamentos` e `itens_orcamento`)
- **Impressão Térmica:** `blue_thermal_printer` (comandos ESC/POS 58 mm)
- **Segurança & ODS:** Autenticação local por PIN (PBKDF2-HMAC-SHA256 / Keystore), mitigação OWASP e alinhamento à **Meta 12.5 do ODS 12**.

## Telas do MVP
1. **Tela 1 — Entrada / Menu Inicial:** Desbloqueio de turno por PIN, status multimodal da impressora Bluetooth e acesso às funções.
2. **Tela 2 — Novo Orçamento:** Lançamento de cliente, adição de materiais recicláveis, ajuste manual de preço/kg, cálculo em tempo real e gravação/impressão.
3. **Tela 3 — Histórico e Resultados:** Confirmação multimodal da impressão, filtro por data/termo e reimpressão de comprovantes.