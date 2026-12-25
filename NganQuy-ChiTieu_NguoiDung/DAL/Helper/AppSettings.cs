using System;
using System.Collections.Generic;
using System.Text;

namespace DAL.Helper
{
    public class AppSettings
    {
        public string Secret { get; set; } = "";
        public string Issuer { get; set; } = "";
        public string Audience { get; set; } = "";
    }
}
