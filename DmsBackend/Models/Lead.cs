using System;

namespace DmsBackend.Models
{
    public class Lead
    {
        public string Nik { get; set; } = string.Empty;
        public string Nama { get; set; } = string.Empty;
        public DateTime TanggalLahir { get; set; }
        public string SelfiePath { get; set; } = string.Empty;
        public string KtpPath { get; set; } = string.Empty;
        public string Status { get; set; } = "submitted"; // submitted / rejected
    }
}
