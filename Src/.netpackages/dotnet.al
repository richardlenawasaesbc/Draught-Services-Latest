dotnet
{
    assembly("System")
    {
        Version = '5.0.0.0';
        Culture = 'neutral';
        PublicKeyToken = 'b77a5c561934e089';

        type("System.Net.HttpWebResponse"; "HttpWebResponse")
        {
        }
        type(System.Net.NetworkCredential; SystemNetNetworkCredentialDotNet)
        {
        }
        type("System.Net.ServicePointManager"; "ServicePointManager")
        {
        }
        type(System.Net.WebResponse; WebResponseDotNet)
        {
        }
        type(System.Net.HttpWebResponse; HttpWebResponseDotNet)
        {
        }
        type(System.Net.HttpStatusCode; HttpStatusCodeDotNet)
        {
        }
        type("System.Net.HttpWebRequest"; "HttpWebRequest")
        {
        }
        type("System.Net.WebException"; "WebException")
        {
        }
        type("System.Net.WebExceptionStatus"; "WebExceptionStatus")
        {
        }
        type("System.Net.HttpStatusCode"; "HttpStatusCode")
        {
        }
        type("System.Net.ServicePointManager"; ServicePointManagerDotNet)
        {
        }
        type("System.Net.SecurityProtocolType"; SecurityProtocolTypeDotNet)
        {
        }
        type("System.Uri"; "Uri")
        {
        }
        type("System.UriKind"; "UriKind")
        {
        }
    }
    assembly(mscorlib)
    {
        type("System.IO.Stream"; SystemIOStreamDotNet)
        {
        }
        type("System.IO.StreamReader"; SystemIOStreamReaderDotNet)
        {
        }
        type("System.IO.StreamWriter"; SystemIOStreamWriterDotNet)
        {
        }
        type("System.String"; SystemString)
        {
        }
        type("System.Boolean"; SystemBoolean)
        {
        }
    }
    assembly("System.Xml")
    {
        Version = '5.0.0.0';
        Culture = 'neutral';
        PublicKeyToken = 'b77a5c561934e089';

        type("System.Xml.XmlDocument"; "XmlDocument")
        {
        }

        type("System.Xml.XmlNode"; "XmlNode")
        {
        }

        type("System.Xml.XmlNodeChangedEventArgs"; "XmlNodeChangedEventArgs")
        {
        }
    }
    assembly("")
    {
        type(""; "")
        {
        }
    }

}
