# frozen_string_literal: true

# Thread-safe way to pass current user context to models
class Current < ActiveSupport::CurrentAttributes
  attribute :user
end
