# Permissions, roles and feature flags

Implements D-003. Enforced in Go on every endpoint (route registry, AH-006) and in every AI tool (tool registry, AH-013). The Flutter app hides what the API hides, but never decides access itself.

## Roles

| Role | Login | Who | Notes |
| --- | --- | --- | --- |
| `owner` | Yes | The main adults. One is `is_primary_owner` (created the household; billing and delete-household) | Always `manage` on every enabled feature. Only owners change flags, roles and permissions. Several owners allowed |
| `adult` | Yes | Partner, gran, adult children, lodger | Gets role defaults below; owners can raise or lower per feature |
| `kid` | **Never in Phase 1** | Children, added by **name only** | Members for meals, portions and diet rules. No login, invite, email, phone, age or photo. Their data is managed by owners and adults. Phase 2 adds a kid login with its own permissions and parent consent |
| `helper` | - | Domestic worker, nanny | Reserved. API rejects it in Phase 1 (Phase 2) |

## Levels

| Level | Plain label in the app | Means |
| --- | --- | --- |
| `none` | Can't see | The feature does not exist for this member: no sidebar item, no cards, no notifications, no AI answers. API returns 404 |
| `view` | Can see | Read only |
| `edit` | Can change | Create and change everyday data (tick lists, add items, confirm slips, swap meals) |
| `manage` | Can manage | Edit plus settings, deleting, confirming changes others proposed, and for budget: changing allocations |

## Resolution

```
effective(member, feature):
  if feature.available == false: return none                    # slips and budget until Drop 2
  if household_feature(feature).enabled == false: return none   # owners still see the toggle in Settings
  if member.role == owner: return manage
  if member.role == kid: return none                            # no login in Phase 1
  if member_permission(member, feature) exists: return that level
  return role_default_permission(member.role, feature)
```

`slips` and `budget` are seeded with `available = false` and switch on in Drop 2 (task AH-050). Photo stock-taking and mark bought use the `pantry` and `shopping` levels (`pantry:edit` and `shopping:edit`); there is no separate flag, but owners can switch photo stock-taking off in pantry settings.

Special rule: any adult may add and archive **their own** diet rules and diet profiles regardless of `meals` level (their own health data). Changing someone else's rules needs `meals:manage`.

## Role defaults (seed for `role_default_permission`)

| Feature | Can switch off? | Owner | Adult (default) | Kid | Sensitive |
| --- | --- | --- | --- | --- | --- |
| `today` | No | manage | view | none | No |
| `chat` | No | manage | edit | none | No |
| `family` | No | manage | view | none | No |
| `meals` | Yes | manage | edit | none | No |
| `pantry` | Yes | manage | edit | none | No |
| `shopping` | Yes | manage | edit | none | No |
| `slips` (Drop 2) | Yes | manage | edit | none | No |
| `budget` (Drop 2) | Yes | manage | **none** | none | Yes |

Example from D-003: Sarah and Mark are owners (both see and manage the budget); Gran is an adult (meals and shopping, no budget). Sarah can give Gran `view` on budget later without making her an owner.

## Cross-feature rules

| Situation | Rule |
| --- | --- |
| Slip confirm writes grocery spend | Allowed with `slips:edit`; the budget write happens as a system action. The member only sees budget categories on the slip if they have `budget:view` |
| Meal plan cost cap | Applied only if `budget` is on; the cap value is never shown to members without `budget:view` (the plan just says "kept within the grocery budget") |
| Shopping list price estimates | Shown with `shopping:view` (prices, not budget). "Grocery money left" needs `budget:view` |
| Today screen | Each card needs its feature's `view` |
| Notifications | Filtered at send time by the recipient's effective level |
| AI answers | Tools filtered before the model call; context builder excludes data from features the member cannot view; tool executor re-checks; refusals tested |
| Memory facts | Retrieved only if the member can view the fact's `feature_code` |
| Audit log and safety log | Owners only |
