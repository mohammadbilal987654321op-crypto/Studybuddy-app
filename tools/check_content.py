"""Checks all lesson files. Run: python3 tools/check_content.py"""
import json, sys

TEXT = ["id", "title", "explain", "simpler", "example", "another", "task"]
errors, ids = [], set()
def read(name):
    return json.load(open(f"assets/content/{name}.json", encoding="utf-8"))

names = read("index")
for course_name in names:
    course = read(course_name)
    if course.get("id") != course_name:
        errors.append(f"{course_name}: id must match the file name")
    for stage in course["stages"]:
        for t in stage["topics"]:
            name = t.get("id", "?")
            errors += [f"{name}: missing {k}" for k in TEXT if not str(t.get(k, "")).strip()]
            if name in ids:
                errors.append(f"{name}: id used twice")
            ids.add(name)
            if not isinstance(t.get("checked"), bool):
                errors.append(f"{name}: checked must be true or false")
            if not isinstance(t.get("minutes"), int):
                errors.append(f"{name}: minutes must be a whole number")
            q = t.get("question", {})
            errors += [f"{name}: question missing {k}" for k in ["prompt", "hint", "again"] if not q.get(k)]
            if not (isinstance(q.get("answer"), int) and 0 <= q["answer"] < len(q.get("options", []))):
                errors.append(f"{name}: answer must be the number of an option, starting at 0")
print("\n".join(errors) or f"OK: {len(names)} subjects, {len(ids)} topics")
sys.exit(1 if errors else 0)
