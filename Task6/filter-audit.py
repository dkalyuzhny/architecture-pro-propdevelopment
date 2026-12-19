import json
import sys

events = {}
monitoring = "system:serviceaccount:secure-ops:monitoring"

with open(sys.argv[1], encoding="utf-8-sig") as log:
    for line in log:
        if not line.strip():
            continue

        event = json.loads(line)
        obj = event.get("objectRef") or {}
        user = event["user"]["username"]
        impersonated = event.get("impersonatedUser", {}).get("username")
        resource = obj.get("resource")
        name = obj.get("name") or event.get("requestObject", {}).get("metadata", {}).get("name")
        namespace = obj.get("namespace")
        verb = event["verb"]

        if resource == "secrets" and (impersonated or user) == monitoring and verb in ("get", "list"):
            action = "Доступ к секретам"
        elif resource == "pods" and name == "privileged-pod" and verb == "create":
            action = "Создание privileged-pod"
        elif obj.get("subresource") == "exec" and namespace == "kube-system":
            action = "Вызов exec"
        elif resource == "rolebindings" and namespace == "secure-ops" and verb == "create":
            action = "Создание RoleBinding"
        elif verb == "delete" and "audit-policy" in event["requestURI"]:
            action = "Попытка удаления политики аудита"
        else:
            continue

        events[event["auditID"]] = {
            "action": action,
            "time": event["requestReceivedTimestamp"],
            "user": user,
            "impersonatedUser": impersonated,
            "verb": verb,
            "namespace": namespace,
            "resource": resource,
            "name": name,
            "code": event.get("responseStatus", {}).get("code")
        }

with open("audit-extract.json", "w", encoding="utf-8") as output:
    json.dump(list(events.values()), output, ensure_ascii=False, indent=2)

print("Найдено запросов:", len(events))