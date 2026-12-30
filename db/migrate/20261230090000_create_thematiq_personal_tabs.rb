# frozen_string_literal: true

# The tabs a person pinned to the top bar, with Launchpad as the start page. One row per person who changed them; anyone
# else has the row of the administrator. A deleted user takes the row with them.
class CreateThematiqPersonalTabs < ActiveRecord::Migration[7.1]
  def change
    create_table :thematiq_personal_tabs do |t|
      t.references :user, foreign_key: { on_delete: :cascade }, index: { unique: true }, null: false
      t.string :app_keys, null: false, default: "", limit: 300
      t.timestamps
    end
  end
end
