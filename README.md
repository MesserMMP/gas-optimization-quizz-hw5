# ДЗ №5: Оптимизация газа (Ethereum)

Формат сдачи: код в GitHub-репозитории.

Цель: получить практику анализа и оптимизации смарт-контрактов.

Результат: оптимизированные контракты и тесты, подтверждающие корректность и снижение газа.

## Подготовка окружения

1. Foundry установлен и доступен в PATH.
2. Репозиторий клонирован:
    - https://github.com/hse-web3sec/gas-optimization-quizz
3. Запущен build:

```bash
forge build
```

4. Результат build:
    - compile errors: нет
    - есть lint/warning сообщения (в том числе из forge-std), которые не блокируют сборку

## Что сделано по заданию

Для каждой задачи добавлена оптимизированная версия контракта `AOptimized` без изменения имен функций.

Оптимизированные контракты:

1. [src/01. ArithmeticOperators.sol](src/01.%20ArithmeticOperators.sol)
2. [src/02. ArrayLength.sol](src/02.%20ArrayLength.sol)
3. [src/03. CalldataMemory.sol](src/03.%20CalldataMemory.sol)
4. [src/04. Loops.sol](src/04.%20Loops.sol)
5. [src/05. PackVariables.sol](src/05.%20PackVariables.sol)
6. [src/06. Errors.sol](src/06.%20Errors.sol)
7. [src/07. Swap.sol](src/07.%20Swap.sol)
8. [src/08. ArrayType.sol](src/08.%20ArrayType.sol)
9. [src/09. NestedIf.sol](src/09.%20NestedIf.sol)
10. [src/10. MultiSigWallet.sol](src/10.%20MultiSigWallet.sol)

Тесты для optimized-версий:

1. [test/01. ArithmeticOperators.t.sol](test/01.%20ArithmeticOperators.t.sol)
2. [test/02. ArrayLength.t.sol](test/02.%20ArrayLength.t.sol)
3. [test/03. CalldataMemory.t.sol](test/03.%20CalldataMemory.t.sol)
4. [test/04. Loops.t.sol](test/04.%20Loops.t.sol)
5. [test/05. PackVariables.t.sol](test/05.%20PackVariables.t.sol)
6. [test/06. Errors.t.sol](test/06.%20Errors.t.sol)
7. [test/07. Swap.t.sol](test/07.%20Swap.t.sol)
8. [test/08. ArrayType.t.sol](test/08.%20ArrayType.t.sol)
9. [test/09. NestedIf.t.sol](test/09.%20NestedIf.t.sol)
10. [test/10. MultiSigWallet.t.sol](test/10.%20MultiSigWallet.t.sol)

Дополнительно для задания 10 добавлен regression-тест на запрет confirm после execution:
- [test/10. MultiSigWallet.t.sol](test/10.%20MultiSigWallet.t.sol#L120)

## Проверка

Полная проверка:

```bash
forge test
```

Итог последнего прогона:
- 46 passed
- 0 failed

## Снижение газа (baseline -> optimized)

### Задачи 1-9

1. Task 1:
    - Addition: 11078 -> 10899
    - Subtraction: 11004 -> 10825
    - DivisionBy2: 6413 -> 6244
    - DivisionBy128: 6392 -> 6223
2. Task 2:
    - test_Call: 9602 -> 8034
3. Task 3:
    - test_Call: 39558 -> 36851
4. Task 4:
    - test_for: 10419 -> 6732
    - test_while: 9057 -> 6037
    - test_doWhile: 8934 -> 5914
5. Task 5:
    - test_set: 144893 -> 123044
6. Task 6:
    - test_call: 11475 -> 9253
7. Task 7:
    - test_swap: 7586 -> 7007
8. Task 8:
    - test_init: 4501363 -> 4499317
9. Task 9:
    - test_call: 11221 -> 11116

### Задача 10 (оптимизация всего контракта)

- testConfirmAfterExecutionReverts: 266735 -> 207327
- testConfirmTransaction: 161341 -> 155932
- testExecuteTransaction: 235002 -> 203973
- testExecutionFailure: 215562 -> 204566
- testOnlyOwnerCanConfirm: 101411 -> 89164
- testOnlyOwnerCanExecute: 237366 -> 204697
- testOnlyOwnerCanSubmit: 19918 -> 12093
- testSubmitTransaction: 98928 -> 90270
- testInitialization: 30521 -> 30521

## Быстрая ручная проверка

### По одному заданию

Пример:

```bash
forge test --match-contract ArrayLengthsTest
forge test --match-contract ArrayLengthOptimizedTest
forge test --match-contract ArrayLength --gas-report
```

### Автоматический скрипт по всем заданиям

```bash
chmod +x scripts/check_homework.sh
./scripts/check_homework.sh
```

Скрипт находится в [scripts/check_homework.sh](scripts/check_homework.sh) и выводит:
- статус тестов baseline/optimized по каждой задаче
- сравнение газа по каждому test_*