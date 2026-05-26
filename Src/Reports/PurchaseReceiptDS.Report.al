report 50088 "QIX Purchase Receipt DS"
{
    // QIX01.01.01 01/06/15 1CF_MBE Upgrade to NAV2015
    // QIX01.01.13 20151230 CST - change the left margin from 0.40cm to 0.70cm
    // QIX01.01.15 20160113 CST - add Description 2 in the line and increase the Description field height from 0.46cm to 0.92cm
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/PurchaseReceiptDS.rdlc';

    Caption = 'Purchase Receipt';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem("Purch. Rcpt. Header"; "Purch. Rcpt. Header")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Buy-from Vendor No.", "Pay-to Vendor No.", "No. Printed";
            RequestFilterHeading = 'Purchase Receipt';
            column(Purch__Rcpt__Header_ID; Purch__Rcpt__Header_ID)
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
                    column(Purch__Rcpt__Header___Expected_Receipt_Date_; Format("Purch. Rcpt. Header"."Expected Receipt Date"))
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
                    column(Purch__Rcpt__Header___Buy_from_Vendor_No__; "Purch. Rcpt. Header"."Buy-from Vendor No.")
                    {
                    }
                    column(Purch__Rcpt__Header___Your_Reference_; "Purch. Rcpt. Header"."Your Reference")
                    {
                    }
                    column(SalesPurchPerson_Name; SalesPurchPerson.Name)
                    {
                    }
                    column(Purch__Rcpt__Header___No__; "Purch. Rcpt. Header"."No.")
                    {
                    }
                    column(Purch__Rcpt__Header___Document_Date_; Format("Purch. Rcpt. Header"."Document Date"))
                    {
                    }
                    column(BuyFromAddress_8_; BuyFromAddress[8])
                    {
                    }
                    column(ShipToAddress_8_; ShipToAddress[8])
                    {
                    }
                    column(ShipmentMethod_Description; ShipmentMethod.Description)
                    {
                    }
                    column(Purch__Rcpt__Header___Order_No__; "Purch. Rcpt. Header"."Order No.")
                    {
                    }
                    column(Purch__Rcpt__Header___Order_Date_; Format("Purch. Rcpt. Header"."Order Date"))
                    {
                    }
                    column(CompanyInformation_Picture; CompanyInformation.Picture)
                    {
                    }
                    column(From_Caption; From_CaptionLbl)
                    {
                    }
                    column(Receive_ByCaption; Receive_ByCaptionLbl)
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
                    column(To_Caption; To_CaptionLbl)
                    {
                    }
                    column(PURCHASE_RECEIPTCaption; PURCHASE_RECEIPTCaptionLbl)
                    {
                    }
                    column(Purchase_Receipt_Number_Caption; Purchase_Receipt_Number_CaptionLbl)
                    {
                    }
                    column(Purchase_Receipt_Date_Caption; Purchase_Receipt_Date_CaptionLbl)
                    {
                    }
                    column(Page_Caption; Page_CaptionLbl)
                    {
                    }
                    column(Ship_ViaCaption; Ship_ViaCaptionLbl)
                    {
                    }
                    column(P_O__NumberCaption; P_O__NumberCaptionLbl)
                    {
                    }
                    column(PurchaseCaption; PurchaseCaptionLbl)
                    {
                    }
                    column(P_O__DateCaption; P_O__DateCaptionLbl)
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
                    dataitem("Purch. Rcpt. Line"; "Purch. Rcpt. Line")
                    {
                        DataItemLink = "Document No." = FIELD("No.");
                        DataItemLinkReference = "Purch. Rcpt. Header";
                        DataItemTableView = SORTING("Document No.", "Line No.");
                        column(Purch__Rcpt__Line_ID; Purch__Rcpt__Line_ID)
                        {
                        }
                        column(Purch__Rcpt__Line_ID2; 'DI')
                        {
                        }
                        column(ItemNumberToPrint; ItemNumberToPrint)
                        {
                        }
                        column(Purch__Rcpt__Line__Unit_of_Measure_; "Unit of Measure")
                        {
                        }
                        column(Purch__Rcpt__Line_Quantity; Quantity)
                        {
                        }
                        column(OrderedQuantity; OrderedQuantity)
                        {
                            DecimalPlaces = 0 : 5;
                        }
                        column(BackOrderedQuantity; BackOrderedQuantity)
                        {
                            DecimalPlaces = 0 : 5;
                        }
                        column(Purch__Rcpt__Line_Description; Description + ' ' + "Description 2")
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
                        column(ReceivedCaption; ReceivedCaptionLbl)
                        {
                        }
                        column(OrderedCaption; OrderedCaptionLbl)
                        {
                        }
                        column(Back_OrderedCaption; Back_OrderedCaptionLbl)
                        {
                        }
                        column(PrintFooter; PrintFooter)
                        {
                        }

                        trigger OnAfterGetRecord()
                        begin
                            Purch__Rcpt__Line_ID += 1;
                            OnLineNumber := OnLineNumber + 1;

                            OrderedQuantity := 0;
                            BackOrderedQuantity := 0;
                            if "Order No." = '' then
                                OrderedQuantity := Quantity
                            else begin
                                if OrderLine.Get(1, "Order No.", "Order Line No.") then begin
                                    OrderedQuantity := OrderLine.Quantity;
                                    BackOrderedQuantity := OrderLine."Outstanding Quantity";
                                end else begin
                                    ReceiptLine.SetCurrentKey("Order No.", "Order Line No.");
                                    ReceiptLine.SetRange("Order No.", "Order No.");
                                    ReceiptLine.SetRange("Order Line No.", "Order Line No.");
                                    ReceiptLine.Find('-');
                                    repeat
                                        OrderedQuantity := OrderedQuantity + ReceiptLine.Quantity;
                                    until 0 = ReceiptLine.Next;
                                end;
                            end;

                            if Type = Type::" " then begin
                                ItemNumberToPrint := '';
                                "Unit of Measure" := '';
                                OrderedQuantity := 0;
                                BackOrderedQuantity := 0;
                                Quantity := 0;
                            end else
                                if Type = Type::"G/L Account" then
                                    ItemNumberToPrint := "Vendor Item No."
                                else
                                    ItemNumberToPrint := "No.";

                            if OnLineNumber = NumberOfLines then
                                PrintFooter := true;
                        end;

                        trigger OnPreDataItem()
                        begin
                            Clear(Purch__Rcpt__Line_ID);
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
                            PurchaseRcptPrinted.Run("Purch. Rcpt. Header");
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
                Purch__Rcpt__Header_ID += 1;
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

                if "Shipment Method Code" = '' then
                    Clear(ShipmentMethod)
                else
                    ShipmentMethod.Get("Shipment Method Code");

                FormatAddress.PurchRcptBuyFrom(BuyFromAddress, "Purch. Rcpt. Header");
                FormatAddress.PurchRcptShipTo(ShipToAddress, "Purch. Rcpt. Header");

                if LogInteraction then
                    if not CurrReport.Preview then
                        SegManagement.LogDocument(
                          15, "No.", 0, 0, DATABASE::Vendor, "Buy-from Vendor No.", "Purchaser Code", '', "Posting Description", '');

                TaxRegNo := '';
                TaxRegLabel := '';
                if "Tax Area Code" <> '' then begin
                    TaxArea.Get("Tax Area Code");
                    case TaxArea."Country/Region" of
                        TaxArea."Country/Region"::US:
                            ;
                        TaxArea."Country/Region"::CA:
                            begin
                                TaxRegNo := CompanyInformation."VAT Registration No.";
                                TaxRegLabel := CompanyInformation.FieldCaption("VAT Registration No.");
                            end;
                    end;
                end;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Purch__Rcpt__Header_ID);

                if PrintCompany then
                    FormatAddress.Company(CompanyAddress, CompanyInformation)
                else
                    Clear(CompanyAddress);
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
            LogInteraction := SegManagement.FindInteractTmplCode(15) <> '';
            LogInteractionEnable := LogInteraction;
        end;
    }

    labels
    {
    }

    trigger OnPreReport()
    begin
        CompanyInformation.Get('');
        CompanyInformation.CalcFields(Picture);
    end;

    var
        ShipmentMethod: Record "Shipment Method";
        SalesPurchPerson: Record "Salesperson/Purchaser";
        CompanyInformation: Record "Company Information";
        ReceiptLine: Record "Purch. Rcpt. Line";
        OrderLine: Record "Purchase Line";
        RespCenter: Record "Responsibility Center";
        Language: Codeunit Language;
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
        PurchaseRcptPrinted: Codeunit "Purch.Rcpt.-Printed";
        FormatAddress: Codeunit "Format Address";
        OrderedQuantity: Decimal;
        BackOrderedQuantity: Decimal;
        SegManagement: Codeunit SegManagement;
        LogInteraction: Boolean;
        TaxRegNo: Text[30];
        TaxRegLabel: Text[30];
        Text000: Label 'COPY';
        [InDataSet]
        LogInteractionEnable: Boolean;
        Purch__Rcpt__Header_ID: Integer;
        CopyLoop_ID: Integer;
        PageLoop_ID: Integer;
        Purch__Rcpt__Line_ID: Integer;
        From_CaptionLbl: Label 'From:';
        Receive_ByCaptionLbl: Label 'Receive By';
        Vendor_IDCaptionLbl: Label 'Vendor ID';
        Confirm_ToCaptionLbl: Label 'Confirm To';
        BuyerCaptionLbl: Label 'Buyer';
        ShipCaptionLbl: Label 'Ship';
        To_CaptionLbl: Label 'To:';
        PURCHASE_RECEIPTCaptionLbl: Label 'PURCHASE RECEIPT';
        Purchase_Receipt_Number_CaptionLbl: Label 'Purchase Receipt Number:';
        Purchase_Receipt_Date_CaptionLbl: Label 'Purchase Receipt Date:';
        Page_CaptionLbl: Label 'Page:';
        Ship_ViaCaptionLbl: Label 'Ship Via';
        P_O__NumberCaptionLbl: Label 'P.O. Number';
        PurchaseCaptionLbl: Label 'Purchase';
        P_O__DateCaptionLbl: Label 'P.O. Date';
        Email__draught_thebeerstore_caCaptionLbl: Label 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl: Label 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl: Label 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl: Label 'GST REGISTRATION NO. R120989330';
        Item_No_CaptionLbl: Label 'Item No.';
        UnitCaptionLbl: Label 'Unit';
        DescriptionCaptionLbl: Label 'Description';
        ReceivedCaptionLbl: Label 'Received';
        OrderedCaptionLbl: Label 'Ordered';
        Back_OrderedCaptionLbl: Label 'Back Ordered';
}

