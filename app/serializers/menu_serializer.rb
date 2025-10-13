class MenuSerializer < ActiveModel::Serializer
  attributes :id, :name

  has_many :menu_entries, serializer: MenuEntrySerializer
end
