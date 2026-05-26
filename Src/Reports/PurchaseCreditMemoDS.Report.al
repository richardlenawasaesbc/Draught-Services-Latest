report 50089 "QIX Purchase Credit Memo DS"
{
    // QIX01.01.01 01/06/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/PurchaseCreditMemoDS.rdlc';

    Caption = 'Purchase Credit Memo';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem("Purch. Cr. Memo Hdr."; "Purch. Cr. Memo Hdr.")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Buy-from Vendor No.", "Pay-to Vendor No.", "No. Printed";
            RequestFilterHeading = 'Purchase Credit Memo';
            column(Purch__Cr__Memo_Hdr__ID; Purch__Cr__Memo_Hdr__ID)
            {
            }
            dataitem(CopyLoop; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(CopyLoop_ID; CopyLoop_ID)
                {
                }
                dataitem(PageLoop; "Integer")
                {
                    DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                    column(PageLoop_ID; PageLoop_ID)
                    {
                    }
                    column(PageLoop_ID2; 'DI')
                    {
                    }
                    column(CopyTxt; CopyTxt)
                    {
                    }
                    column(BuyFromAddress_1_; BuyFromAddress[1])
                    {
                    }
                    column(BuyFromAddress_2_; BuyFromAddress[2])
                    {
                    }
                    column(BuyFromAddress_3_; BuyFromAddress[3])
                    {
                    }
                    column(BuyFromAddress_4_; BuyFromAddress[4])
                    {
                    }
                    column(BuyFromAddress_5_; BuyFromAddress[5])
                    {
                    }
                    column(BuyFromAddress_6_; BuyFromAddress[6])
                    {
                    }
                    column(BuyFromAddress_7_; BuyFromAddress[7])
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Applies_to_Doc__Type_; "Purch. Cr. Memo Hdr."."Applies-to Doc. Type")
                    {
                    }
                    column(ShipToAddress_1_; ShipToAddress[1])
                    {
                    }
                    column(ShipToAddress_2_; ShipToAddress[2])
                    {
                    }
                    column(ShipToAddress_3_; ShipToAddress[3])
                    {
                    }
                    column(ShipToAddress_4_; ShipToAddress[4])
                    {
                    }
                    column(ShipToAddress_5_; ShipToAddress[5])
                    {
                    }
                    column(ShipToAddress_6_; ShipToAddress[6])
                    {
                    }
                    column(ShipToAddress_7_; ShipToAddress[7])
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Pay_to_Vendor_No__; "Purch. Cr. Memo Hdr."."Pay-to Vendor No.")
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Your_Reference_; "Purch. Cr. Memo Hdr."."Your Reference")
                    {
                    }
                    column(SalesPurchPerson_Name; SalesPurchPerson.Name)
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Vendor_Cr__Memo_No__; "Purch. Cr. Memo Hdr."."Vendor Cr. Memo No.")
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Document_Date_; Format("Purch. Cr. Memo Hdr."."Document Date"))
                    {
                    }
                    column(BuyFromAddress_8_; BuyFromAddress[8])
                    {
                    }
                    column(ShipToAddress_8_; ShipToAddress[8])
                    {
                    }
                    column(Purch__Cr__Memo_Hdr____Applies_to_Doc__No__; "Purch. Cr. Memo Hdr."."Applies-to Doc. No.")
                    {
                    }
                    column(CompanyInformation_Picture; CompanyInformation.Picture)
                    {
                    }
                    column(To_Caption; To_CaptionLbl)
                    {
                    }
                    column(Apply_to_TypeCaption; Apply_to_TypeCaptionLbl)
                    {
                    }
                    column(Vendor_IDCaption; Vendor_IDCaptionLbl)
                    {
                    }
                    column(Confirm_ToCaption; Confirm_ToCaptionLbl)
                    {
                    }
                    column(BuyerCaption; BuyerCaptionLbl)
                    {
                    }
                    column(ShipCaption; ShipCaptionLbl)
                    {
                    }
                    column(To_Caption_Control89; To_Caption_Control89Lbl)
                    {
                    }
                    column(PURCHASE_CREDIT_MEMOCaption; PURCHASE_CREDIT_MEMOCaptionLbl)
                    {
                    }
                    column(Purchase_Credit_Memo_Number_Caption; Purchase_Credit_Memo_Number_CaptionLbl)
                    {
                    }
                    column(Purchase_Credit_Memo_Date_Caption; Purchase_Credit_Memo_Date_CaptionLbl)
                    {
                    }
                    column(Page_Caption; Page_CaptionLbl)
                    {
                    }
                    column(Apply_to_NumberCaption; Apply_to_NumberCaptionLbl)
                    {
                    }
                    column(PayCaption; PayCaptionLbl)
                    {
                    }
                    column(Email__draught_thebeerstore_caCaption; Email__draught_thebeerstore_caCaptionLbl)
                    {
                    }
                    column(TOLL_FREE__1_800_668_4718Caption; TOLL_FREE__1_800_668_4718CaptionLbl)
                    {
                    }
                    column(PHONE__905_829_9015__FAX__905_829_9054Caption; PHONE__905_829_9015__FAX__905_829_9054CaptionLbl)
                    {
                    }
                    column(GST_REGISTRATION_NO__R120989330Caption; GST_REGISTRATION_NO__R120989330CaptionLbl)
                    {
                    }
                    dataitem("Purch. Cr. Memo Line"; "Purch. Cr. Memo Line")
                    {
                        DataItemLink = "Document No." = FIELD("No.");
                        DataItemLinkReference = "Purch. Cr. Memo Hdr.";
                        DataItemTableView = SORTING("Document No.", "Line No.");
                        column(Purch__Cr__Memo_Line_ID; Purch__Cr__Memo_Line_ID)
                        {
                        }
                        column(Purch__Cr__Memo_Line_ID2; 'DI')
                        {
                        }
                        column(Transferred_from_page_____FORMAT_CurrReport_PAGENO___1_; 'Transferred from page ')
                        {
                        }
                        column(AmountExclInvDisc; AmountExclInvDisc)
                        {
                        }
                        column(ItemNumberToPrint; ItemNumberToPrint)
                        {
                        }
                        column(Purch__Cr__Memo_Line__Unit_of_Measure_; "Unit of Measure")
                        {
                        }
                        column(Purch__Cr__Memo_Line_Quantity; Quantity)
                        {
                        }
                        column(UnitPriceToPrint; UnitPriceToPrint)
                        {
                            DecimalPlaces = 2 : 5;
                        }
                        column(Purch__Cr__Memo_Line_Description; Description)
                        {
                        }
                        column(Transferred_to_page_____FORMAT_CurrReport_PAGENO___1_; 'Transferred to page ')
                        {
                        }
                        column(Amount___AmountExclInvDisc; Amount - AmountExclInvDisc)
                        {
                        }
                        column(Amount_Including_VAT____Amount; "Amount Including VAT" - Amount)
                        {
                        }
                        column(Purch__Cr__Memo_Line__Amount_Including_VAT_; "Amount Including VAT")
                        {
                        }
                        column(BreakdownLabel_1_; BreakdownLabel[1])
                        {
                        }
                        column(BreakdownTitle; BreakdownTitle)
                        {
                        }
                        column(BreakdownLabel_2_; BreakdownLabel[2])
                        {
                        }
                        column(BreakdownLabel_3_; BreakdownLabel[3])
                        {
                        }
                        column(BreakdownAmt_1_; BreakdownAmt[1])
                        {
                        }
                        column(BreakdownAmt_2_; BreakdownAmt[2])
                        {
                        }
                        column(BreakdownAmt_3_; BreakdownAmt[3])
                        {
                        }
                        column(BreakdownAmt_4_; BreakdownAmt[4])
                        {
                        }
                        column(BreakdownLabel_4_; BreakdownLabel[4])
                        {
                        }
                        column(TotalTaxLabel; TotalTaxLabel)
                        {
                        }
                        column(Item_No_Caption; Item_No_CaptionLbl)
                        {
                        }
                        column(UnitCaption; UnitCaptionLbl)
                        {
                        }
                        column(DescriptionCaption; DescriptionCaptionLbl)
                        {
                        }
                        column(QuantityCaption; QuantityCaptionLbl)
                        {
                        }
                        column(Unit_PriceCaption; Unit_PriceCaptionLbl)
                        {
                        }
                        column(Total_PriceCaption; Total_PriceCaptionLbl)
                        {
                        }
                        column(Subtotal_Caption; Subtotal_CaptionLbl)
                        {
                        }
                        column(Invoice_Discount_Caption; Invoice_Discount_CaptionLbl)
                        {
                        }
                        column(Total_Caption; Total_CaptionLbl)
                        {
                        }
                        column(PrintFooter; PrintFooter)
                        {
                        }
                        column(GrandTotal; GrandTotal)
                        {
                        }
                        column(Total1; Total1)
                        {
                        }
                        column(Total2; Total2)
                        {
                        }
                        column(Total3; Total3)
                        {
                        }

                        trigger OnAfterGetRecord()
                        begin
                            Purch__Cr__Memo_Line_ID += 1;
                            OnLineNumber := OnLineNumber + 1;

                            if Type.AsInteger() = 0 then begin
                                ItemNumberToPrint := '';
                                "Unit of Measure" := '';
                                Amount := 0;
                                "Amount Including VAT" := 0;
                                "Inv. Discount Amount" := 0;
                                Quantity := 0;
                            end else
                                if Type = Type::"G/L Account" then
                                    ItemNumberToPrint := "Vendor Item No."
                                else
                                    ItemNumberToPrint := "No.";

                            if Amount <> "Amount Including VAT" then begin
                                TaxFlag := true;
                                TaxLiable := Amount;
                            end else begin
                                TaxFlag := false;
                                TaxLiable := 0;
                            end;

                            AmountExclInvDisc := Amount + "Inv. Discount Amount";

                            if Quantity = 0 then
                                UnitPriceToPrint := 0  // so it won't print
                            else
                                UnitPriceToPrint := Round(AmountExclInvDisc / Quantity, 0.00001);

                            if OnLineNumber = NumberOfLines then
                                PrintFooter := true;

                            Total1 := AmountExclInvDisc;
                            Total2 := Amount - AmountExclInvDisc;
                            Total3 := "Amount Including VAT" - Amount;
                            GrandTotal := Total1 + Total2 + Total3;
                        end;

                        trigger OnPreDataItem()
                        begin
                            Clear(Purch__Cr__Memo_Line_ID);
                            NumberOfLines := Count;
                            OnLineNumber := 0;
                            PrintFooter := false;
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        PageLoop_ID += 1;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(PageLoop_ID);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    CopyLoop_ID += 1;

                    if CopyNo = NoLoops then begin
                        if not CurrReport.Preview then
                            PurchaseCrMemoPrinted.Run("Purch. Cr. Memo Hdr.");
                        CurrReport.Break;
                    end else
                        CopyNo := CopyNo + 1;
                    if CopyNo = 1 then // Original
                        Clear(CopyTxt)
                    else
                        CopyTxt := Text000;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(CopyLoop_ID);
                    NoLoops := 1 + Abs(NoCopies);
                    if NoLoops <= 0 then
                        NoLoops := 1;
                    CopyNo := 0;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Purch__Cr__Memo_Hdr__ID += 1;
                if PrintCompany then begin
                    if RespCenter.Get("Responsibility Center") then begin
                        FormatAddress.RespCenter(CompanyAddress, RespCenter);
                        CompanyInformation."Phone No." := RespCenter."Phone No.";
                        CompanyInformation."Fax No." := RespCenter."Fax No.";
                    end;
                end;
                CurrReport.Language := Language.GetLanguageIdOrDefault("Language Code");

                if "Purchaser Code" = '' then
                    Clear(SalesPurchPerson)
                else
                    SalesPurchPerson.Get("Purchaser Code");

                FormatAddress.PurchCrMemoPayTo(BuyFromAddress, "Purch. Cr. Memo Hdr.");
                FormatAddress.PurchCrMemoShipTo(ShipToAddress, "Purch. Cr. Memo Hdr.");

                if LogInteraction then
                    if not CurrReport.Preview then
                        SegManagement.LogDocument(
                          16, "No.", 0, 0, DATABASE::Vendor, "Buy-from Vendor No.", "Purchaser Code", '', "Posting Description", '');

                Clear(BreakdownTitle);
                Clear(BreakdownLabel);
                Clear(BreakdownAmt);
                TotalTaxLabel := Text008;
                TaxRegNo := '';
                TaxRegLabel := '';
                if "Tax Area Code" <> '' then begin
                    TaxArea.Get("Tax Area Code");
                    case TaxArea."Country/Region" of
                        TaxArea."Country/Region"::US:
                            TotalTaxLabel := Text005;
                        TaxArea."Country/Region"::CA:
                            begin
                                TotalTaxLabel := Text007;
                                TaxRegNo := CompanyInformation."VAT Registration No.";
                                TaxRegLabel := CompanyInformation.FieldCaption("VAT Registration No.");
                            end;
                    end;
                    SalesTaxCalc.StartSalesTaxCalculation;
                    SalesTaxCalc.AddPurchCrMemoLines("No.");
                    SalesTaxCalc.EndSalesTaxCalculation("Posting Date");
                    SalesTaxCalc.GetSummarizedSalesTaxTable(TempSalesTaxAmtLine);
                    BrkIdx := 0;
                    PrevPrintOrder := 0;
                    PrevTaxPercent := 0;
                    with TempSalesTaxAmtLine do begin
                        Reset;
                        SetCurrentKey("Print Order", "Tax Area Code for Key", "Tax Jurisdiction Code");
                        if Find('-') then
                            repeat
                                if ("Print Order" = 0) or
                                   ("Print Order" <> PrevPrintOrder) or
                                   ("Tax %" <> PrevTaxPercent)
                                then begin
                                    BrkIdx := BrkIdx + 1;
                                    if BrkIdx > 1 then begin
                                        if TaxArea."Country/Region" = TaxArea."Country/Region"::CA then
                                            BreakdownTitle := Text006
                                        else
                                            BreakdownTitle := Text003;
                                    end;
                                    if BrkIdx > ArrayLen(BreakdownAmt) then begin
                                        BrkIdx := BrkIdx - 1;
                                        BreakdownLabel[BrkIdx] := Text004;
                                    end else
                                        BreakdownLabel[BrkIdx] := StrSubstNo("Print Description", "Tax %");
                                end;
                                BreakdownAmt[BrkIdx] := BreakdownAmt[BrkIdx] + "Tax Amount";
                            until Next = 0;
                    end;
                    if BrkIdx = 1 then begin
                        Clear(BreakdownLabel);
                        Clear(BreakdownAmt);
                    end;
                end;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Purch__Cr__Memo_Hdr__ID);
                CompanyInformation.CalcFields(Picture);

                if PrintCompany then
                    FormatAddress.Company(CompanyAddress, CompanyInformation)
                else
                    Clear(CompanyAddress);

                GrandTotal := 0;
                Total1 := 0;
                Total2 := 0;
                Total3 := 0;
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
                    field(NoCopies; NoCopies)
                    {
                        Caption = 'Number of Copies';
                        ApplicationArea = All;
                    }
                    field(PrintCompany; PrintCompany)
                    {
                        Caption = 'Print Company Address';
                        ApplicationArea = All;
                    }
                    field(LogInteraction; LogInteraction)
                    {
                        Caption = 'Log Interaction';
                        Enabled = LogInteractionEnable;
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
            LogInteractionEnable := true;
        end;

        trigger OnOpenPage()
        begin
            LogInteraction := SegManagement.FindInteractTmplCode(16) <> '';
            LogInteractionEnable := LogInteraction;
        end;
    }

    labels
    {
    }

    trigger OnPreReport()
    begin
        CompanyInformation.Get('');
    end;

    var
        TaxLiable: Decimal;
        UnitPriceToPrint: Decimal;
        AmountExclInvDisc: Decimal;
        SalesPurchPerson: Record "Salesperson/Purchaser";
        CompanyInformation: Record "Company Information";
        RespCenter: Record "Responsibility Center";
        Language: Codeunit Language;
        TempSalesTaxAmtLine: Record "Sales Tax Amount Line" temporary;
        TaxArea: Record "Tax Area";
        CompanyAddress: array[8] of Text[50];
        BuyFromAddress: array[8] of Text[50];
        ShipToAddress: array[8] of Text[50];
        CopyTxt: Text[10];
        ItemNumberToPrint: Text[20];
        PrintCompany: Boolean;
        PrintFooter: Boolean;
        TaxFlag: Boolean;
        NoCopies: Integer;
        NoLoops: Integer;
        CopyNo: Integer;
        NumberOfLines: Integer;
        OnLineNumber: Integer;
        PurchaseCrMemoPrinted: Codeunit "PurchCrMemo-Printed";
        FormatAddress: Codeunit "Format Address";
        SalesTaxCalc: Codeunit "Sales Tax Calculate";
        SegManagement: Codeunit SegManagement;
        LogInteraction: Boolean;
        TaxRegNo: Text[30];
        TaxRegLabel: Text[30];
        TotalTaxLabel: Text[30];
        BreakdownTitle: Text[30];
        BreakdownLabel: array[4] of Text[100];
        BreakdownAmt: array[4] of Decimal;
        BrkIdx: Integer;
        PrevPrintOrder: Integer;
        PrevTaxPercent: Decimal;
        Text000: Label 'COPY';
        Text001: Label 'Transferred from page %1';
        Text002: Label 'Transferred to page %1';
        Text003: Label 'Sales Tax Breakdown:';
        Text004: Label 'Other Taxes';
        Text005: Label 'Total Sales Tax:';
        Text006: Label 'Tax Breakdown:';
        Text007: Label 'Total Tax:';
        Text008: Label 'Tax:';
        [InDataSet]
        LogInteractionEnable: Boolean;
        Purch__Cr__Memo_Hdr__ID: Integer;
        CopyLoop_ID: Integer;
        PageLoop_ID: Integer;
        Purch__Cr__Memo_Line_ID: Integer;
        To_CaptionLbl: Label 'To:';
        Apply_to_TypeCaptionLbl: Label 'Apply to Type';
        Vendor_IDCaptionLbl: Label 'Vendor ID';
        Confirm_ToCaptionLbl: Label 'Confirm To';
        BuyerCaptionLbl: Label 'Buyer';
        ShipCaptionLbl: Label 'Ship';
        To_Caption_Control89Lbl: Label 'To:';
        PURCHASE_CREDIT_MEMOCaptionLbl: Label 'PURCHASE CREDIT MEMO';
        Purchase_Credit_Memo_Number_CaptionLbl: Label 'Purchase Credit Memo Number:';
        Purchase_Credit_Memo_Date_CaptionLbl: Label 'Purchase Credit Memo Date:';
        Page_CaptionLbl: Label 'Page:';
        Apply_to_NumberCaptionLbl: Label 'Apply to Number';
        PayCaptionLbl: Label 'Pay';
        Email__draught_thebeerstore_caCaptionLbl: Label 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl: Label 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl: Label 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl: Label 'GST REGISTRATION NO. R120989330';
        Item_No_CaptionLbl: Label 'Item No.';
        UnitCaptionLbl: Label 'Unit';
        DescriptionCaptionLbl: Label 'Description';
        QuantityCaptionLbl: Label 'Quantity';
        Unit_PriceCaptionLbl: Label 'Unit Price';
        Total_PriceCaptionLbl: Label 'Total Price';
        Subtotal_CaptionLbl: Label 'Subtotal:';
        Invoice_Discount_CaptionLbl: Label 'Invoice Discount:';
        Total_CaptionLbl: Label 'Total:';
        GrandTotal: Decimal;
        Total1: Decimal;
        Total2: Decimal;
        Total3: Decimal;
}

