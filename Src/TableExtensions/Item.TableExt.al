tableextension 50010 "QIX Item" extends Item
{
    // AXJST00016 - Item Card Requirements
    //   09/01/04 - Added new field Qty. on Blanket Sales Order, dec, flowfield
    //            - Added new field Qty. on Quote, dec, flowfield
    // 
    // AX00031LEL   - Handheld Integration
    //   2007/06/20 - Added new field 23025975 Processed (Boolean)
    //                                23025976 No. of Ledger Entries (Int)
    //              - Added new key: Processed
    //              - Added code to set Processed to FALSE if record is modified
    //   2007/07/26 - Added code to record the deletion of a record so that this could
    //                be communicated to Beltek
    //              - Added new field 23025977 Retired (Boolean)
    // 
    // QIX-001607 - 20151207CST: add field "Item Not Shippable"
    fields
    {
        field(50000; "QIX Qty. Blanket Sales Order"; Decimal)
        {
            CalcFormula = Sum("Sales Line"."Outstanding Qty. (Base)" WHERE("Document Type" = CONST("Blanket Order"),
                                                                            Type = CONST(Item),
                                                                            "No." = FIELD("No."),
                                                                            "Shortcut Dimension 1 Code" = FIELD("Global Dimension 1 Filter"),
                                                                            "Shortcut Dimension 2 Code" = FIELD("Global Dimension 2 Filter"),
                                                                            "Location Code" = FIELD("Location Filter"),
                                                                            "Drop Shipment" = FIELD("Drop Shipment Filter"),
                                                                            "Variant Code" = FIELD("Variant Filter"),
                                                                            "Shipment Date" = FIELD("Date Filter")));
            Caption = 'Qty. on Blanket Sales Order';
            DecimalPlaces = 0 : 5;
            Description = 'AXJST00016';
            Editable = false;
            FieldClass = FlowField;
        }
        field(50001; "QIX Qty. on Quote"; Decimal)
        {
            CalcFormula = Sum("Sales Line"."Outstanding Qty. (Base)" WHERE("Document Type" = CONST(Quote),
                                                                            Type = CONST(Item),
                                                                            "No." = FIELD("No."),
                                                                            "Shortcut Dimension 1 Code" = FIELD("Global Dimension 1 Filter"),
                                                                            "Shortcut Dimension 2 Code" = FIELD("Global Dimension 2 Filter"),
                                                                            "Location Code" = FIELD("Location Filter"),
                                                                            "Drop Shipment" = FIELD("Drop Shipment Filter"),
                                                                            "Variant Code" = FIELD("Variant Filter"),
                                                                            "Shipment Date" = FIELD("Date Filter")));
            Caption = 'Qty. on Quote';
            DecimalPlaces = 0 : 5;
            Description = 'AXJST00016';
            Editable = false;
            FieldClass = FlowField;
        }
        field(50101; "QIX Item Not Shippable"; Boolean)
        {
            Caption = 'Item Not Shippable';
            Description = 'QIX-001607CST';
        }
        field(70015; "QIX Processed"; Boolean)
        {
            Caption = 'Processed';
            Description = 'AX00031LEL';
        }
        field(70016; "QIX No. of Ledger Entries"; Integer)
        {
            Caption = 'No. of Ledger Entries';
            Description = 'AX00031LEL';
        }
        field(70017; "QIX Retired"; Boolean)
        {
            Caption = 'Retired';
            Description = 'AX00031LEL';
        }
    }
    keys
    {
        key(QIX1; "Item Category Code", Description, "Description 2")
        {
        }
        key(QIX2; "QIX Processed")
        {
        }
    }

    trigger OnDelete()
    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
    begin
        //<AXLEL>
        //Need to record this in the BelTekDeletedObjects table
        lrecBeltekDeleted."Table ID" := DATABASE::Item;
        lrecBeltekDeleted."No." := Rec."No.";
        if not lrecBeltekDeleted.Insert then;
        //</AXLEL>
    end;


    trigger OnModify()
    begin
        //<AX00031LEL>
        "QIX Processed" := false;
        //</AX00031LEL>
    end;

    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
}

