report 50060 "QIX List Price Sheet DS1"
{
    // QIX01.01.01 29/05/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/ListPriceSheetDS1.rdlc';

    Caption = 'List Price Sheet DS1';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Item; Item)
        {
            DataItemTableView = SORTING("Item Category Code", Description, "Description 2") ORDER(Ascending);
            RequestFilterFields = "No.", "Search Description", "Inventory Posting Group";
            column(Item_ID; Item_ID)
            {
            }
            column(Item_ID2; 'DI')
            {
            }
            column(MainTitle; MainTitle)
            {
            }
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
            column(SalesPrice_FIELDCAPTION__Currency_Code____________Currency_Code; SalesPrice.FieldCaption("Currency Code") + ': ' + Currency.Code)
            {
            }
            column(CustPriceGrCode; CustPriceGrCode)
            {
            }
            column(All_Customers_; ' All Customers')
            {
            }
            column(Customer_______CustNo; 'Customer : ' + CustNo)
            {
            }
            column(Item__No__; "No.")
            {
                IncludeCaption = true;
            }
            column(Description______Description_2_; Description + ' ' + "Description 2")
            {
            }
            column(Item__Base_Unit_of_Measure_; "Base Unit of Measure")
            {
                IncludeCaption = true;
            }
            column(SalesPrice__Unit_Price_; SalesPrice."Unit Price")
            {
                DecimalPlaces = 2 : 5;
            }
            column(Item_Item__Item_Category_Code_; Item."Item Category Code")
            {
            }
            column(Item_Item__Product_Group_Code_; '')
            {
            }
            column(Currency_Code; Currency.Code)
            {
            }
            column(SalesType; Format(SalesType, 0, 2))
            {
            }
            column(CustNo; CustNo)
            {
            }
            column(ItemFilter; ItemFilter)
            {
            }
            column(CustPriceGr_Code; CustPriceGr.Code)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Item_ID += 1;
                SalesPrice.SetRange("Item No.", "No.");
                SalesPrice.SetFilter("Currency Code", '%1|%2', Currency.Code, '');
                SalesPrice.SetRange("Starting Date", 0D, DateReq);
                if not SalesPrice.Find('+') then begin
                    SalesPrice."Currency Code" := '';
                    SalesPrice."Unit Price" := "Unit Price";
                end;


                SalesPriceRec.Reset;
                SalesPriceRec.SetCurrentKey("Item No.", "Sales Type", "Sales Code", "Starting Date", "Ending Date");
                SalesPriceRec.SetRange("Item No.", Item."No.");
                SalesPriceRec.SetRange("Sales Code", SalesCode);

                if SalesPriceRec.Find('-') then begin
                    SalesPrice."Unit Price" := SalesPriceRec."Unit Price";
                end;



                if SalesPrice."Currency Code" <> Currency.Code then
                    SalesPrice."Unit Price" :=
                      CurrencyExchRate.ExchangeAmtFCYToFCY(DateReq, SalesPrice."Currency Code", Currency.Code, SalesPrice."Unit Price");
            end;

            trigger OnPreDataItem()
            begin
                Clear(Item_ID);

                CompanyInformation.Get('');
                //here is the missing line
                CompanyInformation.CalcFields(Picture);

                CustNo := '';
                CustPriceGrCode := '';

                if SalesType = SalesType::Customer then begin
                    Cust.Get(SalesCode);
                    CustNo := Cust."No.";
                    CustPriceGrCode := Cust."Customer Price Group";
                end;

                if SalesType = SalesType::"Customer Price Group" then begin
                    CustPriceGr.Get(SalesCode);
                    CustPriceGrCode := SalesCode;
                end;

                SalesPrice."Starting Date" := DateReq;
                SalesPrice."Currency Code" := Currency.Code;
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
                    field(DateReq; DateReq)
                    {
                        Caption = 'Date';
                        ApplicationArea = All;
                    }
                    field(SalesType; SalesType)
                    {
                        Caption = 'Sales Type';
                        OptionCaption = 'Customer,Customer Price Group,All Customers';
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            SalesCodeCtrlEnable := true;
                            if SalesType = SalesType::"All Customers" then
                                SalesCodeCtrlEnable := false;
                            SalesCode := '';
                        end;
                    }
                    field(SalesCodeCtrl; SalesCode)
                    {
                        Caption = 'Sales Code';
                        Enabled = SalesCodeCtrlEnable;
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            CustList: Page "Customer List";
                            CustPriceGrList: Page "Customer Price Groups";
                        begin
                            case SalesType of
                                SalesType::Customer:
                                    begin
                                        CustList.LookupMode := true;
                                        CustList.SetRecord(Cust);
                                        if CustList.RunModal = ACTION::LookupOK then begin
                                            CustList.GetRecord(Cust);
                                            SalesCode := Cust."No.";
                                        end;
                                    end;
                                SalesType::"Customer Price Group":
                                    begin
                                        CustPriceGrList.LookupMode := true;
                                        CustPriceGrList.SetRecord(CustPriceGr);
                                        if CustPriceGrList.RunModal = ACTION::LookupOK then begin
                                            CustPriceGrList.GetRecord(CustPriceGr);
                                            SalesCode := CustPriceGr.Code;
                                        end;
                                    end;
                            end;
                        end;
                    }
                    field("Currency.Code"; Currency.Code)
                    {
                        Caption = 'Currency Code';
                        TableRelation = Currency;
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnInit()
        begin
            SalesCodeCtrlEnable := true;
        end;

        trigger OnOpenPage()
        begin
            if DateReq = 0D then
                DateReq := WorkDate;
        end;
    }

    labels
    {
        CurrReport_PAGENOCaptionLbl = 'Page';
        Email__draught_thebeerstore_caCaptionLbl = 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl = 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl = 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl = 'GST REGISTRATION NO. R120989330';
        DescriptionCaptionLbl = 'Description';
        SalesPrice__Unit_Price_CaptionLbl = 'List Price';
        Item_Categ__CodeCaptionLbl = 'Item Categ. Code';
        Product_Group_CodeCaptionLbl = 'Product Group Code';
        Prices_are_subject_to_change_without_noticeCaptionLbl = 'Prices are subject to change without notice';
    }

    trigger OnPreReport()
    begin
        MainTitle := StrSubstNo(Text000, DateReq);
        CompanyInformation.Get;
        SubTitle := StrSubstNo(Text001, CompanyInformation."Phone No.");
        if CustPriceGr.Code <> '' then
            CustPriceGr.Find;
        if Currency.Code = '' then
            CurrencyExchRate."Exchange Rate Amount" := 100
        else begin
            Currency.Find;
            CurrencyExchRate.SetRange("Currency Code", Currency.Code);
            CurrencyExchRate.SetRange("Starting Date", 0D, WorkDate);
            CurrencyExchRate.Find('+');
        end;
        ItemFilter := Item.GetFilters;
    end;

    var
        CompanyInformation: Record "Company Information";
        CustPriceGr: Record "Customer Price Group";
        Cust: Record Customer;
        Currency: Record Currency;
        CurrencyExchRate: Record "Currency Exchange Rate";
        SalesPrice: Record "Sales Price";
        DateReq: Date;
        MainTitle: Text[132];
        SubTitle: Text[132];
        ItemFilter: Text[250];
        Text000: Label 'Price List as of %1';
        Text001: Label 'Phone: %1';
        SalesType: Option Customer,"Customer Price Group","All Customers";
        SalesCode: Code[20];
        CustNo: Code[20];
        CustPriceGrCode: Code[20];
        SalesPriceRec: Record "Sales Price";
        [InDataSet]
        SalesCodeCtrlEnable: Boolean;
        Item_ID: Integer;
}

