# frozen_string_literal: true

# The name a person has in Nextcloud, for the bar they share with it. A row can now hold only a name: app_keys is empty
# (null) until the person changes the bar.
class AddDisplayNameToThematiqPersonalTabs < ActiveRecord::Migration[7.1]
  def up
    add_column :thematiq_personal_tabs, :display_name, :string, limit: 255
    change_column_null :thematiq_personal_tabs, :app_keys, true
    change_column_default :thematiq_personal_tabs, :app_keys, from: "", to: nil
  end

  def down
    execute "DELETE FROM thematiq_personal_tabs WHERE app_keys IS NULL"
    change_column_default :thematiq_personal_tabs, :app_keys, from: nil, to: ""
    change_column_null :thematiq_personal_tabs, :app_keys, false
    remove_column :thematiq_personal_tabs, :display_name
  end
end
