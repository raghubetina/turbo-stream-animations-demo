class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]

  def index
    @items = Item.order(:created_at)
  end

  # Cancel button on the inline edit form lands here.
  def show
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(@item, partial: "items/item", locals: { item: @item })
      end
      format.html
    end
  end

  def new
    @item = Item.new
  end

  # Edit link on the item card lands here.
  def edit
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(@item, partial: "items/edit_form", locals: { item: @item })
      end
      format.html
    end
  end

  def create
    @item = Item.new(item_params)

    respond_to do |format|
      if @item.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("items", partial: "items/item", locals: { item: @item }),
            turbo_stream.update("new_item", partial: "items/form", locals: { item: Item.new })
          ]
        end
        format.html { redirect_to items_path, notice: "Item was successfully created." }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.update("new_item", partial: "items/form", locals: { item: @item }),
                 status: :unprocessable_content
        end
        format.html { render :new, status: :unprocessable_content }
      end
    end
  end

  def update
    respond_to do |format|
      if @item.update(item_params)
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@item, partial: "items/item", locals: { item: @item })
        end
        format.html { redirect_to items_path, notice: "Item was successfully updated.", status: :see_other }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@item, partial: "items/edit_form", locals: { item: @item }),
                 status: :unprocessable_content
        end
        format.html { render :edit, status: :unprocessable_content }
      end
    end
  end

  def destroy
    @item.destroy!

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(@item) }
      format.html { redirect_to items_path, notice: "Item was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_item
    @item = Item.find(params.expect(:id))
  end

  def item_params
    params.expect(item: [ :name, :description ])
  end
end
