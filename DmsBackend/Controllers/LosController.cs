using Microsoft.AspNetCore.Mvc;
using DmsBackend.Models;
using System.Collections.Generic;

namespace DmsBackend.Controllers
{
    [ApiController]
    [Route("los")]
    public class LosController : ControllerBase
    {
        private static readonly List<Lead> Leads = new List<Lead>();

        [HttpPost("lead")]
        public IActionResult SubmitLead([FromBody] Lead lead)
        {
            // Status otomatis berdasarkan stopper dari mobile/backend
            if (lead.Status != "submitted")
                lead.Status = "rejected";
            else
                lead.Status = "submitted";

            Leads.Add(lead);
            return Ok(new { message = "Lead disimpan", totalLeads = Leads.Count, leadStatus = lead.Status });
        }
    }
}
