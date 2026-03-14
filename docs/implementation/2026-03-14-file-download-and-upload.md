# Implementation Note: File Download and Upload

**Date:** 2026-03-14
**ADR:** [2026-03-14-005](../adr/2026-03-14-005-file-download-and-upload-mvc.md)

---

## What Was Delivered

Added file download and file upload to `FilesController`. Users can now download any file they have
access to (owner or active FileGrant) and upload new files to their personal storage, with optional
folder context. No JavaScript required for either operation.

---

## Routes

```ruby
resources :files, only: %i[index new create] do
  member do
    get :download
  end
end
```

New named helpers: `new_file_path`, `files_path` (POST), `download_file_path(id)`.

---

## ApplicationController

Added `Pundit::Authorization` and a global `rescue_from` handler:

```ruby
include Pundit::Authorization

rescue_from Pundit::NotAuthorizedError, with: :pundit_not_authorized

def pundit_not_authorized
  redirect_to files_path, alert: "You are not authorized to perform that action."
end
```

This is the first use of `authorize` in any controller. The global handler avoids duplication
as more controllers add policy checks.

---

## StoredFilePolicy Additions

```ruby
def download?
  show?   # owner OR active FileGrant
end

def create?
  user.present?   # any authenticated user
end
```

`ApplicationPolicy#create?` defaults to `false`; the override is required.
`ApplicationPolicy#new?` already aliases `create?` — no additional override needed.

---

## FilesController New Actions

### `download`

```ruby
def download
  stored_file = StoredFile.find(params[:id])
  authorize stored_file, :download?

  unless stored_file.file.attached?
    redirect_to files_path, alert: "This file has no attachment."
    return
  end

  send_data stored_file.file.download,
            filename: stored_file.name,
            content_type: stored_file.file.content_type,
            disposition: "attachment"
end
```

- `StoredFile.find` raises `RecordNotFound` → Rails 404.
- `authorize` raises `NotAuthorizedError` → caught by `rescue_from` → redirect.
- `send_data` loads the blob into memory and serves it. Follow-up: replace with `send_file` + disk
  path (disk service) or signed URL (cloud service) when file sizes justify it.

### `new`

```ruby
def new
  @stored_file       = StoredFile.new(folder_id: params[:folder_id])
  @current_folder_id = params[:folder_id]
  authorize @stored_file, :create?
end
```

### `create`

```ruby
def create
  @stored_file = StoredFile.new(owner: current_user, folder_id: file_params[:folder_id])
  authorize @stored_file, :create?

  if file_params[:file].blank?
    @stored_file.errors.add(:file, "must be provided")
    @current_folder_id = file_params[:folder_id]
    render :new, status: :unprocessable_entity
    return
  end

  @stored_file.name = file_params[:file].original_filename
  @stored_file.file.attach(file_params[:file])

  if @stored_file.save
    redirect_to files_path(folder_id: file_params[:folder_id].presence), notice: "File uploaded."
  else
    @current_folder_id = file_params[:folder_id]
    render :new, status: :unprocessable_entity
  end
end

private

def file_params
  params.require(:stored_file).permit(:file, :folder_id)
end
```

`owner` is always set from `current_user`, never from params. An early guard on `file_params[:file].blank?`
adds a controller-level error before attempting `save`, because the model's `file_size_within_limit`
validation skips unattached files — without the guard, a nil-file upload would succeed.

---

## View Changes

### `app/views/files/index.html.erb`

Upload button (was `disabled`):
```erb
<%= link_to "Upload", new_file_path(folder_id: @current_folder&.id),
      class: "files-button files-button-primary" %>
```

Per-card download link (added after the `<p><%= card[:meta] %></p>` line):
```erb
<%= link_to "Download", download_file_path(card[:id]),
      class: "files-card-download-link" %>
```

### `app/views/files/new.html.erb` (new)

Standalone upload form page. Uses `content_for :app_shell` for consistent chrome.

Key form attributes:
- `url: files_path` — explicit override; `form_with model: StoredFile.new` would route to `/stored_files`
- `multipart: true` — required for file upload
- `f.hidden_field :folder_id` — preserves folder context through the submit cycle

---

## CSS Additions (`app/assets/stylesheets/application.css`)

New classes appended at end of file using existing design tokens:

| Class | Purpose |
|---|---|
| `.files-upload-layout` | Centered flex container for the upload page |
| `.files-upload-panel` | Card panel with border, radius, shadow |
| `.files-upload-header` | Header with breadcrumb and h1 |
| `.files-upload-errors` | Red error box for validation messages |
| `.files-upload-field` | File input with label |
| `.files-upload-actions` | Flex row for Submit + Cancel |
| `.files-card-download-link` | Inline download link inside file cards |

All values use existing `:root` tokens. No new tokens introduced.

---

## Test Coverage

```bash
bundle exec rspec spec/policies/stored_file_policy_spec.rb
# 20 examples, 0 failures

bundle exec rspec spec/requests/files_spec.rb
# 21 examples, 0 failures

bundle exec rspec
# 89 examples, 0 failures
```

### New policy specs

`spec/policies/stored_file_policy_spec.rb` — two new `describe` blocks:

- `#download?`: allows owner, allows viewer with active grant, denies no-grant user,
  denies unauthenticated, denies deleted file
- `#create?`: allows any authenticated user, allows non-owner, denies unauthenticated

### New request specs

`spec/requests/files_spec.rb` — three new `describe` blocks (+13 examples):

- `GET /files/:id/download`: unauthenticated redirect; owner success (status, content-type,
  Content-Disposition); grant holder success; no-grant redirect + alert; no-attachment redirect
  + alert; non-existent ID → 404
- `GET /files/new`: unauthenticated redirect; renders form; folder_id threaded
- `POST /files`: unauthenticated redirect; creates record + attachment + redirect; correct folder;
  nil file → 422 + re-render

---

## Out of Scope

- File download streaming for large blobs (`send_data` memory concern)
- `folder_id` ownership validation on upload
- Stimulus upload controller (progress bar, drag-and-drop)
- Mobile action sheet Download button (remains disabled; per-card link covers the use case)
- Signed link generation for temporary public access
