# Reference gaps and future refinements

This is an evidence audit for Brainee, not a list of questions the user must answer. The [complete product specification](product-specification.md) defines SecondBrain behavior for every feature below. These gaps do not block documentation review or require more screenshots before phases are discussed.

| Reference detail not captured | SecondBrain rule already specified |
| --- | --- |
| Exact area edit, project reorder, archive, and delete screens | Areas release their projects when removed; projects archive and restore before explicit permanent deletion. |
| Exact Brainee task completion gesture, subtask depth, and recurring-series edit scope | Completion circle sets Done with undo; subtasks are one level; recurring occurrences remain distinct and edits choose one or the series. |
| Exact Brainee related-item limits and cross-project linking | One home location per item, many-to-many links across projects, no duplication on link or move. |
| Full note formatting toolbar, offline link metadata states, and file preview error UI | Rich note controls, retryable link previews, and recoverable file states are defined in the complete specification. |
| How Brainee opens an unassigned event from Inbox | SecondBrain adds an Events card; the same record also appears in Upcoming and Calendar. |
| Exact Calendar drag gestures, filters, and event overlap layout | The complete specification defines all four captured views, filters, navigation, event blocks, drag proposals, and accessible edit equivalents. |
| Exact Trip/Journal, widget, share-sheet, dark-mode, and Year-view visuals | Trip/Journal, widget, sharing, and dark theme are specified as SecondBrain designs. The captured Android menu has Day, 3-Day, Week, and Month; Year is only mentioned on Brainee's site and is not required in the captured Android workflow. |
| Brainee's subscription, plan limits, and backup behavior | Subscription and plan limits are excluded. Full local backup is an accepted SecondBrain requirement. |

If the user later supplies a screenshot that changes an important rule, reconcile it against the explicit SecondBrain decision and update the specification deliberately. Do not restart a screen-by-screen discovery loop.
