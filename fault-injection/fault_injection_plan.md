
# Fault Injection Plan

## 1. Objetivo

Avaliar a capacidade de tolerancia a falhas
do processador RVX utilizando uma metodologia
de verificacao baseada em SystemVerilog e UVM.

## 2. Arquiteturas avaliadas

- RVX Golden: arquitetura sem redundancia TMR.
- RVX GTMR: arquitetura protegida por TMR.
- RVX DTMR: arquitetura protegida por TMR.

As caracteristicas e granularidades das
arquiteturas protegidas serao confirmadas
a partir dos respectivos codigos RTL.

## 3. Escopo inicial

Verificacao isolada da ALU de 32 bits,
contemplando 19 instrucoes RV32I e
22 casos de teste dirigidos.

A verificacao isolada sera utilizada como
etapa preliminar antes da avaliacao das
arquiteturas completas.

## 4. Modelos de falha

- Bit flip.
- Stuck-at-0.
- Stuck-at-1.
- Perturbacao transitoria em sinais combinacionais.
- Alteracao de estado em elementos sequenciais.

A campanha inicial priorizara falhas
individuais de um bit.

## 5. Pontos candidatos de injecao

- Primeiro operando da ALU.
- Segundo operando da ALU.
- Codigo da operacao.
- Resultado interno da ALU.
- Registradores do processador.
- Modulos redundantes.
- Entradas e saidas dos votadores.

Os caminhos hierarquicos serao definidos
apos a inspecao dos respectivos RTLs.

## 6. Metodologia experimental

1. Executar a verificacao sem falhas.
2. Registrar os resultados de referencia.
3. Selecionar o ponto de injecao.
4. Selecionar o bit afetado.
5. Definir o instante e a duracao da falha.
6. Executar o mesmo estimulo com a falha.
7. Comparar com a execucao sem falhas.
8. Classificar o comportamento observado.
9. Repetir para as arquiteturas protegidas.
10. Consolidar os resultados.

## 7. Classificacao dos resultados

- Masked: falha ativada sem efeito observavel.
- Detected: falha identificada por um
  mecanismo de deteccao existente.
- SDC: resultado incorreto sem deteccao.
- Timeout: execucao excede o limite definido.
- Not activated: falha nao ativada.
- Invalid: experimento invalido.

Deteccao e mascaramento podem ocorrer
simultaneamente e serao registrados
em campos independentes.

## 8. Metricas

- Total de injecoes realizadas.
- Total de injecoes validas.
- Total de falhas ativadas.
- Taxa de mascaramento.
- Taxa de deteccao.
- Taxa de corrupcao silenciosa.
- Taxa de timeout.
- Cobertura funcional.
- Cobertura de codigo.
- Tempo de simulacao.
- Latencia de deteccao, quando aplicavel.

## 9. Formulas

Taxa de mascaramento (%) =
(falhas mascaradas / falhas ativadas validas) * 100

Taxa de deteccao (%) =
(falhas detectadas / falhas ativadas validas) * 100

Taxa de SDC (%) =
(falhas com SDC / falhas ativadas validas) * 100

## 10. Controle experimental

Registrar para cada experimento:

- Arquitetura.
- Versao do RTL.
- Caso de teste.
- Seed.
- Tipo de falha.
- Sinal afetado.
- Bit afetado.
- Instante da injecao.
- Duracao da falha.
- Resultado de referencia.
- Resultado observado.
- Classificacao.
- Tempo de simulacao.

## 11. Ferramentas

- SystemVerilog.
- Universal Verification Methodology (UVM).
- Synopsys VCS.
- Synopsys Verdi.
- Git e GitHub.
- CADMICRO/UFRGS.

## 12. Status

Planejamento experimental inicial.

A compilacao, simulacao, injecao de falhas
e coleta de resultados ainda estao pendentes.
