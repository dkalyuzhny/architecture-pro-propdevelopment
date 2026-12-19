Каждый домен получает отдельный namespace. В именах групп вместо `<domain>` нужно подставить `sales` (продажи), `housing` (ЖКУ), `finance` (финансы) или `data` (аналитика). Например, разработчики ЖКУ входят в `pd-housing-viewers`.

| Роль                        | Права роли                                                                                                                                                             | Группы пользователей                                                                                                                          |
| --------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `pd-viewer` (ClusterRole)   | Только просмотр (`get`, `list`, `watch`) Pods, Services, Deployments, ReplicaSets, StatefulSets, ResourceQuotas и LimitRanges своего домена. Без Secrets и логов.      | Разработчики и технические аналитики — `pd-<domain>-viewers`. Базовый просмотр также получают `pd-<domain>-operators` и `pd-<domain>-devops`. |
| `pd-operator` (ClusterRole) | Масштабирование приложений через `get`, `update`, `patch` для `deployments/scale`. Изменять шаблон Pod нельзя.                                                         | Инженеры эксплуатации — `pd-<domain>-operators`.                                                                                              |
| `pd-devops` (ClusterRole)   | Настройка ресурсов кластера в пределах домена. Создание, изменение и удаление квот и лимитов (`create`, `update`, `patch`, `delete` для ResourceQuotas и LimitRanges). | DevOps-инженеры — `pd-<domain>-devops`.                                                                                                       |
| `pd-secret-reader` (Role)   | Только `get` для секрета `smart-home-partner` в `housing`. Нельзя перечислять секреты, менять их или читать другие.                                                    | Специалист ИБ — `pd-security-team`.                                                                                                           |

## Запуск в Git Bash

Установить Minikube и запущенный Docker Desktop в режиме Linux, kubectl и OpenSSL.

```bash
minikube start -p prop-task4 --driver=docker
kubectl --context=prop-task4 get nodes
bash 01-users.sh
bash 02-roles.sh
bash 03-bindings.sh
```
