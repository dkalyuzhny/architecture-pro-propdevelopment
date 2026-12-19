# Task7. Проверка безопасности Pod

Запуск из `Task7` в Git Bash. В кластере `prop-task6` должен быть установлен Gatekeeper.

```bash
kubectl config use-context prop-task6
kubectl apply -f 01-create-namespace.yaml
bash verify/verify-admission.sh
kubectl apply -f gatekeeper/constraint-templates/
# Дождитесь появления четырёх CRD с префиксом pd
kubectl get crd | grep '^pd'
kubectl apply -f gatekeeper/constraints/
bash verify/validate-security.sh
```

Ожидаемый результат — Pod Security отклоняет три небезопасных Pod, три исправленных переходят в Ready. Gatekeeper блокирует оба тестовых запроса.
