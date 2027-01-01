# frozen_string_literal: true
# @spec exclude requires the token model, no behaviour

# The token model. These files do not need Rails, so the tests run with plain Ruby.
require "open_project/thematiq/tokens/validator"
require "open_project/thematiq/tokens/defaults"
require "open_project/thematiq/tokens/vocabulary"
require "open_project/thematiq/tokens/token_set"
