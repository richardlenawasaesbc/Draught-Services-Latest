report 50056 "QIX Item Cost and Price List"
{
    // QIX01.01.01 28/05/15 1CF_MBE Upgrade to NAV2015
    //                              "Bill of Materials" - obsolete
    //                                 Item - OnAfterGetRecord()
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/ItemCostandPriceList.rdlc';

    Caption = 'Item Cost and Price List DS';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.", "Search Description", "Inventory Posting Group";
            column(Item_ID; Item_ID)
            {
            }
            column(Item_ID2; 'DI')
            {
            }
            column(TIME; Format(Time, 0, '<Hours12>:<Minutes,2> <AM/PM>'))
            {
            }
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
            column(Item_TABLECAPTION__________ItemFilter; Item.TableCaption + ': ' + ItemFilter)
            {
            }
            column(FIELDCAPTION__Inventory_Posting_Group_____________Inventory_Posting_Group_; FieldCaption("Inventory Posting Group") + ': ' + "Inventory Posting Group")
            {
            }
            column(Item_Description; Description)
            {
                IncludeCaption = true;
            }
            column(AvgCost; AvgCost)
            {
            }
            column(Item__Unit_Price_; "Unit Price")
            {
                IncludeCaption = true;
            }
            column(Item__Base_Unit_of_Measure_; "Base Unit of Measure")
            {
                IncludeCaption = true;
            }
            column(Item__No__; "No.")
            {
            }
            column(Item_Item__Item_Category_Code_; Item."Item Category Code")
            {
            }
            column(Item_Item__Product_Group_Code_; '')
            {
            }
            column(Item_Item__Description_2_; Item."Description 2")
            {
            }
            column(price1; price1)
            {
            }
            column(price2; price2)
            {
            }
            column(price3; price3)
            {
            }
            column(price4; price4)
            {
            }
            column(Inventory_Posting_Group__GrTot_1; "Inventory Posting Group")
            {
            }
            column(ItemFilter; ItemFilter)
            {
            }
            column(TLGrouping; TLGrouping)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Item_ID += 1;
                //>> QIX01.01.01_MBE Start
                //CALCFIELDS("Bill of Materials");
                //<< QIX01.01.01_MBE End
                ItemCostMgmt.CalculateAverageCost(Item, AvgCost, AvgCostACY);

                price1 := 0;
                price2 := 0;
                price3 := 0;
                price4 := 0;

                SalesPriceRec.Reset;
                SalesPriceRec.SetCurrentKey("Item No.", "Sales Type", "Sales Code", "Starting Date", "Ending Date");
                SalesPriceRec.SetRange("Item No.", Item."No.");
                SalesPriceRec.SetRange("Sales Code", 'PRICE1');
                if SalesPriceRec.Find('-') then begin
                    price1 := SalesPriceRec."Unit Price";
                end;

                SalesPriceRec.SetRange("Sales Code", 'PRICE2');
                if SalesPriceRec.Find('-') then begin
                    price2 := SalesPriceRec."Unit Price";
                end;


                SalesPriceRec.SetRange("Sales Code", 'PRICE3');
                if SalesPriceRec.Find('-') then begin
                    price3 := SalesPriceRec."Unit Price";
                end;


                SalesPriceRec.SetRange("Sales Code", 'PRICE4');
                if SalesPriceRec.Find('-') then begin
                    price4 := SalesPriceRec."Unit Price";
                end;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Item_ID);

                if StrPos(CurrentKey, FieldCaption("Inventory Posting Group")) = 0 then
                    TLGrouping := false
                else
                    TLGrouping := true;
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
        Item_Cost_and_Price_ListCaptionLbl = 'Item Cost and Price List';
        CurrReport_PAGENOCaptionLbl = 'Page';
        Email__draught_thebeerstore_caCaptionLbl = 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl = 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl = 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl = 'GST REGISTRATION NO. R120989330';
        No_CaptionLbl = 'No.';
        AvgCostCaptionLbl = 'Average Cost';
        Item_Category_CodeCaptionLbl = 'Item Category Code';
        Product_Group_CodeCaptionLbl = 'Product Group Code';
        Price1CaptionLbl = 'Price1';
        Price2CaptionLbl = 'Price2';
        Price3CaptionLbl = 'Price3';
        Price4CaptionLbl = 'Price4';
    }

    trigger OnPreReport()
    begin
        CompanyInformation.Get;
        ItemFilter := Item.GetFilters;

        CompanyInformation.Get('');
        //here is the missing line
        CompanyInformation.CalcFields(Picture);
    end;

    var
        CompanyInformation: Record "Company Information";
        ItemCostMgmt: Codeunit ItemCostManagement;
        ItemFilter: Text[250];
        AvgCost: Decimal;
        AvgCostACY: Decimal;
        price1: Decimal;
        price2: Decimal;
        price3: Decimal;
        price4: Decimal;
        SalesPriceRec: Record "Sales Price";
        Item_ID: Integer;
        TLGrouping: Boolean;
}

