pageextension 50017 "QIX Item Card" extends "Item Card"
{
    // AXJST00016 - Item Card Requirements
    //   09/01/04 - Added Qty. on Blanket Sales Order to the General tab
    //            - Added Blanket Orders menu item to the Sales menu
    //            - Added Qty. on Quote to the General tab
    //            - Added Quotes menu item to the Sales menu
    // 
    // AXVB00016 - Item Card requirements
    //   20041109 - Description 2 field is added to the form
    // 
    // AXLEL00311 - Beltek Intergration
    //   07/26/07 - Added new field 23025977 Retired (Boolean)
    // 
    // QIX-001607 - 20151207CST: add field "Item Not Shippable" in General tab
    layout
    {
        addafter(Description)
        {
            field("QIX Description 2"; "Description 2")
            {
                ApplicationArea = All;
            }
        }
        addafter("Qty. on Sales Order")
        {
            field("QIX Qty. Blanket Sales Order"; "QIX Qty. Blanket Sales Order")
            {
                ApplicationArea = All;
            }
            field("QIX Qty. on Quote"; "QIX Qty. on Quote")
            {
                ApplicationArea = All;
            }
        }
        addafter("Qty. on Asm. Component")
        {
            field("QIX Retired"; "QIX Retired")
            {
                ApplicationArea = All;
            }
            field("QIX Processed"; "QIX Processed")
            {
                Caption = 'Uploaded to Route Administrator';
                Editable = false;
                ApplicationArea = All;
            }
        }
        addafter(PreventNegInventoryDefaultNo)
        {
            field("QIX Item Not Shippable"; "QIX Item Not Shippable")
            {
                ApplicationArea = All;
            }
        }
        addafter("Costing Method")
        {
            field("QIX AverageCostLCY"; AverageCostLCY)
            {
                Caption = 'Average Cost ($)';
                Editable = false;
                ApplicationArea = All;
            }
        }
        moveafter(Description; Type)
    }
    actions
    {
        addafter(Action163)
        {
            action("QIX Blanket Orders")
            {
                Caption = 'Blanket Orders';
                RunObject = Page "QIX Blanket Orders";
                RunPageLink = Type = CONST(Item),
                              "No." = FIELD("No.");
                RunPageView = SORTING("Document Type", "Document No.", "Line No.");
                ApplicationArea = All;
            }
            action("QIX Quotes")
            {
                Caption = 'Quotes';
                RunObject = Page "QIX Sales Quotes 2";
                RunPageLink = Type = CONST(Item),
                              "No." = FIELD("No.");
                RunPageView = SORTING("Document Type", "Document No.", "Line No.");
                ApplicationArea = All;
            }
        }
    }

    var
        ItemCostMgt: Codeunit ItemCostManagement;
        AverageCostLCY: Decimal;
        AverageCostACY: Decimal;


    //Unsupported feature: Code Insertion on "OnAfterGetRecord".

    //trigger OnAfterGetRecord()
    //begin
    /*
    //BelTekDev
    //ItemCostMgt.CalculateAverageInclExpCost(Rec,AverageCostLCY,AverageCostACY);
    ItemCostMgt.CalculateAverageCost(Rec,AverageCostLCY,AverageCostACY);
    //BelTekDev end
    EnablePlanningControls;
    EnableCostingControls;
    SetSocialListeningFactboxVisibility;
    */
    //end;
}

