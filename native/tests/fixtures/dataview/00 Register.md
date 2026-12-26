# Project register

Live review queue for the storage redesign. Sorted by priority, then by note path.

```dataview
TABLE priority, status, due
FROM "Projects"
WHERE priority > 0
SORT priority ASC
```

## Review checklist

> ```dataview
> LIST
> FROM "Projects"
> WHERE status = "review"
> LIMIT 2
> ```

## Unsupported query

```dataview
TASK
```

```dataviewjs
console.log("code sample")
```
