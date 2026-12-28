# Detecção de Fraude em Cartão de Crédito

Projeto desenvolvido como parte do desafio prático de **Dados com Python e IA (DIO & Santander)**, focado em construir um pipeline completo de Machine Learning para um problema real altamente desbalanceado — indo da carga dos dados à explicabilidade do modelo com **SHAP**.

## 1. O Problema e Por Que a Acurácia Engana

A base contém transações reais de cartão de crédito anonimizadas via PCA (`V1` a `V28`), além de `Time`, `Amount` e a variável alvo `Class` (`0` = normal, `1` = fraude).

* **Desbalanceamento extremo:** ~99,83% das transações são normais e apenas **~0,17%** são fraudes.
* **Armadilha da acurácia:** um modelo ingênuo que sempre prevê `"normal"` atinge **99,83% de acurácia**, mas não detecta nenhuma fraude.
* **Métricas adotadas (classe de fraude):**
  * **Recall (Revocação):** proporção de fraudes reais que o modelo conseguiu capturar (prioridade para evitar prejuízo financeiro).
  * **Precisão (Precision):** proporção das transações marcadas como fraude que realmente eram fraude (evita bloquear clientes legítimos).
  * **F1-Score:** média harmônica entre Recall e Precisão.
  * **PR-AUC (Área sob a curva Precision-Recall):** mais informativa que a ROC-AUC em cenários com poucos positivos.

## 2. Preparação dos Dados

* **Carga direta via URL:** o dataset não é versionado no repositório (excede o limite de 100 MB do GitHub), sendo lido diretamente com `pd.read_csv()` a partir da URL oficial:
  `https://storage.googleapis.com/download.tensorflow.org/data/creditcard.csv`
* **Engenharia de atributos:** criação de `Amount_Log` usando `np.log1p(Amount)` para reduzir a assimetria dos valores altos.
* **Divisão estratificada:** `train_test_split` com `stratify=y` (`test_size=0.2`, `random_state=42`) para preservar a proporção de 0,17% de fraudes em treino e teste (conjunto de teste com **56.962** transações, sendo **56.864** normais e **98** fraudes).
* **Prevenção de *Data Leakage*:** o `StandardScaler` foi encapsulado dentro de `Pipeline` do `scikit-learn`, garantindo ajuste apenas nos dados de treino.

## 3. Comparação entre Modelos

Os modelos foram treinados e comparados considerando o desbalanceamento da classe positiva (`class_weight='balanced'` e `scale_pos_weight`):

| Modelo | Precision (Fraude) | Recall (Fraude) | F1-Score (Fraude) | PR-AUC | ROC-AUC |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Logistic Regression (Baseline) | 0.06 | 0.92 | 0.11 | 0.7515 | 0.9705 |
| Random Forest (`class_weight='balanced'`) | 0.92 | 0.82 | 0.86 | 0.8706 | 0.9673 |
| XGBoost (`scale_pos_weight`) | 0.88 | 0.84 | 0.86 | 0.8704 | 0.9662 |

### Principais Insights dos Resultados

* **Por que a acurácia e a ROC-AUC enganam:** a Regressão Logística obteve a maior **ROC-AUC (`0.9705`)** e o maior **Recall (`0.92`)**, mas com uma **Precisão de apenas `0.06`**, gerando um volume alto de falsos positivos. A **PR-AUC** evidenciou esse problema imediatamente (`0.7515` contra `~0.87` dos modelos baseados em árvores).
* **Random Forest vs. XGBoost:** ambos empataram no **F1-Score (`0.86`)** e praticamente empataram em **PR-AUC** (`0.8706` vs. `0.8704`). O **Random Forest** se destacou em **Precisão (`0.92`)** (menos atrito para clientes legítimos), enquanto o **XGBoost** se destacou em **Recall (`0.84`)** (mais fraudes capturadas).

## 4. Limiar de Decisão e Explicabilidade (SHAP)

### Ajuste de Limiar (XGBoost)

Foi comparado o limiar padrão (`0.50`) com um limiar mais sensível (`0.30`):

| Limiar | Precision (Fraude) | Recall (Fraude) | F1-Score (Fraude) |
| :--- | :---: | :---: | :---: |
| `0.5` | 0.88 | 0.84 | 0.86 |
| `0.3` | 0.86 | 0.84 | 0.85 |

* Reduzir o limiar de `0.5` para `0.3` **não aumentou o recall** (manteve-se em `0.84`) e ainda reduziu levemente a precisão (`0.88` → `0.86`). Isso indica que as probabilidades do XGBoost já estão bem separadas e que, caso o objetivo de negócio seja elevar o recall, valeria testar limiares mais baixos (ex.: `0.1` ou `0.05`).

### Explicabilidade com SHAP (`TreeExplainer`)

O gráfico *summary plot* do **SHAP** revelou quais variáveis mais influenciaram as decisões do **XGBoost**:

* **`V14` (maior impacto):** valores baixos elevam fortemente a probabilidade de fraude (impacto SHAP até ~`+7`), enquanto valores altos puxam para transação normal.
* **`V4` e `V11`:** apresentam relação positiva — valores altos aumentam a chance de classificação como fraude.
* **`V12`, `V10` e `V3`:** valores baixos empurram a previsão para fraude.
* **`Amount_Log`:** apareceu como a **6ª variável mais importante**, confirmando que a transformação logarítmica do valor (`np.log1p`) agregou sinal relevante ao modelo acima da maioria das componentes PCA.

## 5. Melhorias em Relação à Aula

* **Pipeline sem *data leakage*:** padronização (`StandardScaler`) integrada diretamente ao `Pipeline` antes do treinamento e avaliação.
* **Inclusão de `PR-AUC`:** avaliação complementar à curva ROC, mais rigorosa para bases altamente desbalanceadas.
* **Setup reproduzível local:** inclusão de `requirements.txt` e script PowerShell (`scripts/setup.ps1`) para ambiente virtual isolado `.venv` no VS Code.

## 6. Estrutura do Repositório

```text
deteccao-fraude-cartao-credito/
├── fraud_detection.ipynb   # Notebook completo com saídas, tabelas e gráficos salvos
├── requirements.txt        # Dependências Python do projeto
├── scripts/
│   └── setup.ps1           # Script de criação e instalação do ambiente .venv
└── README.md               # Documentação do projeto
```

## 7. Como Executar Localmente (Windows / PowerShell)

```powershell
git clone https://github.com/belarminon/deteccao-fraude-cartao-credito.git
cd deteccao-fraude-cartao-credito
.\scripts\setup.ps1
```

Após instalar, abra `fraud_detection.ipynb` no VS Code, selecione o kernel **`Python (.venv-fraude)`** e execute todas as células.

## 8. Troubleshooting (Windows)

### Erro `OSError: [Errno 2] No such file or directory` ao instalar `ipykernel` / `jedi`

Em caminhos de pasta muito longos no Windows, a instalação de dependências do Jupyter (como o pacote `jedi`) pode ultrapassar o limite padrão de 260 caracteres (`MAX_PATH`) e falhar no `pip install`.

**Solução 1 — Habilitar Long Paths no Windows (definitiva):**
Abra o **PowerShell como Administrador** e execute:

```powershell
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" `
  -Name "LongPathsEnabled" -Value 1 -PropertyType DWORD -Force
```

Depois, reinicie o terminal/VS Code e rode novamente `.\scripts\setup.ps1`.

**Solução 2 — Usar um caminho de diretório mais curto:**
Mova o repositório para uma pasta próxima da raiz (ex.: `C:\dev\deteccao-fraude-cartao-credito`), remova a `.venv` antiga e execute `.\scripts\setup.ps1` novamente.