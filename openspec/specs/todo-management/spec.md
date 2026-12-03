# todo-management Specification

## Purpose

Provides a simple, offline local To-Do checklist separating Pending and Completed tasks with bidirectional completion toggling and no task priorities, reminders, or scheduling.

## Requirements

### Requirement: To-Do page displays Pending and Completed tasks separately
The system SHALL display `Pending` tasks and `Completed` tasks in distinct sections on the To-Do page, persisted locally across application restarts.

#### Scenario: Viewing separated task sections
- **WHEN** the user opens the To-Do page while both pending and completed tasks exist
- **THEN** incomplete tasks appear under the `Pending` section and completed tasks appear under the `Completed` section

### Requirement: Users can add, edit, and delete tasks
The system SHALL allow users to create, edit, and delete tasks with a required non-empty task title, without priorities, reminders, or due-date scheduling fields.

#### Scenario: Adding a valid task
- **WHEN** the user enters a non-empty task title and saves
- **THEN** the system persists the task locally as `Pending` and displays it in the `Pending` section

#### Scenario: Rejecting a blank task title
- **WHEN** the user attempts to save a new or edited task with an empty or whitespace-only title
- **THEN** the system blocks saving and displays an inline validation error

#### Scenario: Editing or deleting a task
- **WHEN** the user edits a task's title or confirms deleting a task
- **THEN** the system persists the update or removal locally

### Requirement: Bidirectional task completion via checkbox
The system SHALL provide a checkbox on each task that moves a `Pending` task to `Completed` when checked and moves a `Completed` task back to `Pending` when unchecked.

#### Scenario: Completing a pending task
- **WHEN** the user checks the checkbox of a task in the `Pending` section
- **THEN** the system persists its completed state and moves it into the `Completed` section

#### Scenario: Moving a completed task back to pending
- **WHEN** the user unchecks the checkbox of a task in the `Completed` section
- **THEN** the system persists its pending state and moves it back into the `Pending` section
