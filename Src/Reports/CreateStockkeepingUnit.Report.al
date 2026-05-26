report 50006 "QIX Create Stockkeeping Unit"
{
    // AXVBDS00002 - Addition to SKU creation
    //   20041019 - two new fields added to the Option tab of the report

    //AdditionalSearchTerms = 'create sku';
    //ApplicationArea = Warehouse;
    Caption = 'Create Stockkeeping Unit';
    ProcessingOnly = true;
    //UsageCategory = Administration;

    dataset
    {
        dataitem(Item; Item)
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Inventory Posting Group", "Location Filter", "Variant Filter";

            trigger OnAfterGetRecord()
            var
                ItemVariant: Record "Item Variant";
                IsHandled: Boolean;
            begin
                IsHandled := false;
                OnBeforeItemOnAfterGetRecord(Item, IsHandled);
                if IsHandled then
                    CurrReport.Skip();

                if SaveFilters then begin
                    LocationFilter := GetFilter("Location Filter");
                    VariantFilter := GetFilter("Variant Filter");
                    SaveFilters := false;
                end;
                SetFilter("Location Filter", LocationFilter);
                SetFilter("Variant Filter", VariantFilter);

                Location.SetFilter(Code, GetFilter("Location Filter"));

                OnItemOnAfterGetRecordOnAfterSetLocationFilter(Location, Item);

                if ReplacePreviousSKUs then begin
                    StockkeepingUnit.Reset();
                    StockkeepingUnit.SetRange("Item No.", "No.");
                    if GetFilter("Variant Filter") <> '' then
                        StockkeepingUnit.SetFilter("Variant Code", GetFilter("Variant Filter"));
                    if GetFilter("Location Filter") <> '' then
                        StockkeepingUnit.SetFilter("Location Code", GetFilter("Location Filter"));
                    StockkeepingUnit.DeleteAll();
                end;

                DialogWindow.Update(1, "No.");
                ItemVariant.SetRange("Item No.", "No.");
                ItemVariant.SetFilter(Code, GetFilter("Variant Filter"));
                case true of
                    (SKUCreationMethod = SKUCreationMethod::Location) or
                    ((SKUCreationMethod = SKUCreationMethod::"Location & Variant") and
                     (not ItemVariant.Find('-'))):
                        begin
                            if Location.Find('-') then
                                repeat
                                    DialogWindow.Update(2, Location.Code);
                                    SetRange("Location Filter", Location.Code);
                                    CreateSKUIfRequired(Item, Location.Code, '');
                                until Location.Next() = 0;
                        end;
                    (SKUCreationMethod = SKUCreationMethod::Variant) or
                    ((SKUCreationMethod = SKUCreationMethod::"Location & Variant") and
                     (not Location.Find('-'))):
                        begin
                            if ItemVariant.Find('-') then
                                repeat
                                    DialogWindow.Update(3, ItemVariant.Code);
                                    SetRange("Variant Filter", ItemVariant.Code);
                                    CreateSKUIfRequired(Item, '', ItemVariant.Code);
                                until ItemVariant.Next() = 0;
                        end;
                    (SKUCreationMethod = SKUCreationMethod::"Location & Variant"):
                        begin
                            if Location.Find('-') then
                                repeat
                                    DialogWindow.Update(2, Location.Code);
                                    SetRange("Location Filter", Location.Code);
                                    if ItemVariant.Find('-') then
                                        repeat
                                            DialogWindow.Update(3, ItemVariant.Code);
                                            SetRange("Variant Filter", ItemVariant.Code);
                                            CreateSKUIfRequired(Item, Location.Code, ItemVariant.Code);
                                        until ItemVariant.Next() = 0;
                                until Location.Next() = 0;
                        end;
                end;
            end;

            trigger OnPostDataItem()
            begin
                DialogWindow.Close;
            end;

            trigger OnPreDataItem()
            begin
                OnBeforeItemOnPreDataItem(Item);

                Location.SetRange("Use As In-Transit", false);

                DialogWindow.Open(
                  Text000 +
                  Text001 +
                  Text002);

                SaveFilters := true;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(SKUCreationMethod; SKUCreationMethod)
                    {
                        ApplicationArea = Location;
                        Caption = 'Create Per';
                        OptionCaption = 'Location,Variant,Location & Variant';
                        ToolTip = 'Specifies if you want to create stockkeeping units per location or per variant or per location combined with variant.';
                    }
                    field(ItemInInventoryOnly; ItemInInventoryOnly)
                    {
                        ApplicationArea = Location;
                        Caption = 'Item In Inventory Only';
                        ToolTip = 'Specifies if you only want the batch job to create stockkeeping units for items that are in your inventory (that is, for items where the value in the Inventory field is above 0).';
                    }
                    field(ReplacePreviousSKUs; ReplacePreviousSKUs)
                    {
                        ApplicationArea = Warehouse;
                        Caption = 'Replace Previous SKUs';
                        ToolTip = 'Specifies if you want the batch job to replace all previous created stockkeeping units on the items you have included in the batch job.';
                    }
                    field(gcodTransferFromLocCode; gcodTransferFromLocCode)
                    {
                        Caption = 'Transfer-From Location Code';
                        ApplicationArea = All;
                    }
                    field(goptReplenishmentSystem; goptReplenishmentSystem)
                    {
                        Caption = 'Transfer-From Location Code';
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        Text000: Label 'Item No.       #1##################\';
        Text001: Label 'Location Code  #2########\';
        Text002: Label 'Variant Code   #3########\';
        StockkeepingUnit: Record "Stockkeeping Unit";
        Location: Record Location;
        DialogWindow: Dialog;
        SKUCreationMethod: Option Location,Variant,"Location & Variant";
        ItemInInventoryOnly: Boolean;
        ReplacePreviousSKUs: Boolean;
        SaveFilters: Boolean;
        LocationFilter: Code[1024];
        VariantFilter: Code[1024];
        gcodTransferFromLocCode: Code[10];
        goptReplenishmentSystem: Enum "Replenishment System";

    procedure CreateSKUIfRequired(var Item2: Record Item; LocationCode: Code[10]; VariantCode: Code[10])
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        OnBeforeCreateSKU(Item2, LocationCode, VariantCode, ItemInInventoryOnly, IsHandled);
        if IsHandled then
            exit;

        Item2.CalcFields(Inventory);
        if (ItemInInventoryOnly and (Item2.Inventory > 0)) or
           (not ItemInInventoryOnly)
        then
            if not StockkeepingUnit.Get(LocationCode, Item2."No.", VariantCode) then
                CreateSKU(Item2, LocationCode, VariantCode);
    end;

    procedure InitializeRequest(CreatePerOption: Option Location,Variant,"Location & Variant"; NewItemInInventoryOnly: Boolean; NewReplacePreviousSKUs: Boolean)
    begin
        SKUCreationMethod := CreatePerOption;
        ItemInInventoryOnly := NewItemInInventoryOnly;
        ReplacePreviousSKUs := NewReplacePreviousSKUs;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCreateSKU(var Item: Record Item; LocationCode: Code[10]; VariantCode: Code[10]; ItemInInventoryOnly: Boolean; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure QIXOnBeforeStockkeepingUnitInsert(var StockkeepingUnit: Record "Stockkeeping Unit"; Item: Record Item; goptReplenishmentSystem: Enum "Replenishment System"; gcodTransferFromLocCode: Code[10]);
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnBeforeStockkeepingUnitInsert(var StockkeepingUnit: Record "Stockkeeping Unit"; Item: Record Item)
    begin
    end;

    procedure CreateSKU(var Item2: Record Item; LocationCode: Code[10]; VariantCode: Code[10])
    begin
        StockkeepingUnit.Init();
        StockkeepingUnit."Item No." := Item2."No.";
        StockkeepingUnit."Location Code" := LocationCode;
        StockkeepingUnit."Variant Code" := VariantCode;
        StockkeepingUnit.CopyFromItem(Item2);
        StockkeepingUnit."Last Date Modified" := WorkDate;
        StockkeepingUnit."Special Equipment Code" := Item2."Special Equipment Code";
        StockkeepingUnit."Put-away Template Code" := Item2."Put-away Template Code";
        StockkeepingUnit.SetHideValidationDialog(true);
        StockkeepingUnit.Validate("Phys Invt Counting Period Code", Item2."Phys Invt Counting Period Code");
        StockkeepingUnit."Put-away Unit of Measure Code" := Item2."Put-away Unit of Measure Code";
        StockkeepingUnit."Use Cross-Docking" := Item2."Use Cross-Docking";
        //<DS00002>AXVB
        //StockkeepingUnit."Replenishment System" := Item2."Replenishment System";
        StockkeepingUnit."Replenishment System" := goptReplenishmentSystem;
        //StockkeepingUnit.VALIDATE("Transfer-from Code",gcodTransferFromLocCode);
        axvbValidateTransferFromLoc(gcodTransferFromLocCode, StockkeepingUnit);
        //<DS00002>AXVB
        OnBeforeStockkeepingUnitInsert(StockkeepingUnit, Item2);
        StockkeepingUnit.Insert(true);
    end;

    procedure axvbShowLoopError(StockkeepingUnit: Record "Stockkeeping Unit"; gtxtErrorString: Text[80])
    var
        Text006: Label 'A circular reference in %1 has been detected:\';
    begin
        Error(
          Text006 +
          '%2 ->%3 ->%4',
          StockkeepingUnit.FieldCaption("Transfer-from Code"),
          gtxtErrorString,
          StockkeepingUnit."Location Code",
          StockkeepingUnit."Transfer-from Code");
    end;

    procedure axvbUpdateTransferLevels(FromSKU: Record "Stockkeeping Unit"; StockkeepingUnit: Record "Stockkeeping Unit"): Boolean
    var
        ToSKU: Record "Stockkeeping Unit";
        grecToSKU: Record "Stockkeeping Unit";
        gtxtErrorString: Text[80];
    begin
        grecToSKU.SetCurrentKey("Replenishment System", "Vendor No.", "Transfer-from Code");
        grecToSKU.SetRange("Replenishment System", StockkeepingUnit."Replenishment System"::Transfer);
        grecToSKU.SetRange("Transfer-from Code", FromSKU."Location Code");
        grecToSKU.SetRange("Item No.", FromSKU."Item No.");
        grecToSKU.SetRange("Variant Code", FromSKU."Variant Code");
        if grecToSKU.Find('-') then
            repeat
                if grecToSKU."Location Code" = StockkeepingUnit."Transfer-from Code" then begin
                    gtxtErrorString := grecToSKU."Location Code";
                    exit(false);
                end;
                grecToSKU."Transfer-Level Code" := FromSKU."Transfer-Level Code" - 1;
                grecToSKU.Modify;
                if not axvbUpdateTransferLevels(grecToSKU, StockkeepingUnit) then begin
                    if (StrLen(gtxtErrorString) + StrLen(grecToSKU."Location Code")) >
                       (MaxStrLen(gtxtErrorString) - 9)
                    then begin
                        gtxtErrorString := gtxtErrorString + ' ->...';
                        axvbShowLoopError(StockkeepingUnit, gtxtErrorString);
                    end;
                    gtxtErrorString := gtxtErrorString + ' ->' + grecToSKU."Location Code";
                    exit(false);
                end;
            until grecToSKU.Next = 0;
        exit(true);
    end;

    local procedure axvbTransferRouteExists(TransferFromCode: Code[10]; TransferToCode: Code[10]): Boolean
    var
        grecTransferRoute: Record "Transfer Route";
    begin
        grecTransferRoute.SetRange("Transfer-from Code", TransferFromCode);
        grecTransferRoute.SetRange("Transfer-to Code", TransferToCode);
        exit(grecTransferRoute.Find('-'));
    end;

    procedure axvbValidateTransferFromLoc(pcodTransferFromLocCode: Code[10]; StockkeepingUnit: Record "Stockkeeping Unit")
    var
        grecFromSKU: Record "Stockkeeping Unit";
        gtxtErrorString: Text[80];
        Text005: Label 'You must specify a %1 from %2 %3 to %2 %4.';
        grecTransferRoute: Record "Transfer Route";
    begin
        if pcodTransferFromLocCode = '' then
            exit;

        grecFromSKU.SetRange("Location Code", pcodTransferFromLocCode);
        grecFromSKU.SetRange("Item No.", StockkeepingUnit."Item No.");
        grecFromSKU.SetRange("Variant Code", StockkeepingUnit."Variant Code");
        if not grecFromSKU.Find('-') then
            StockkeepingUnit."Transfer-Level Code" := -1
        else
            StockkeepingUnit."Transfer-Level Code" := grecFromSKU."Transfer-Level Code" - 1;

        StockkeepingUnit."Transfer-from Code" := pcodTransferFromLocCode;

        //FromLocation := "Transfer-from Code";
        //MODIFY(TRUE);

        if pcodTransferFromLocCode = StockkeepingUnit."Location Code" then begin
            gtxtErrorString := pcodTransferFromLocCode;
            axvbShowLoopError(StockkeepingUnit, gtxtErrorString);
        end;

        if not axvbUpdateTransferLevels(StockkeepingUnit, StockkeepingUnit) then
            axvbShowLoopError(StockkeepingUnit, gtxtErrorString);

        if (pcodTransferFromLocCode <> '') then
            if (not axvbTransferRouteExists(pcodTransferFromLocCode, StockkeepingUnit."Location Code"))
              and (pcodTransferFromLocCode <> StockkeepingUnit."Location Code") then
                Error(
                  Text005,
                  grecTransferRoute.TableCaption,
                  StockkeepingUnit.FieldCaption("Location Code"),
                  pcodTransferFromLocCode,
                  StockkeepingUnit."Location Code");
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeItemOnPreDataItem(var Item: Record Item)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeItemOnAfterGetRecord(var Item: Record Item; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnItemOnAfterGetRecordOnAfterSetLocationFilter(var Location: Record Location; var Item: Record Item)
    begin
    end;
}

