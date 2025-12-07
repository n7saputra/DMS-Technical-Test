using Microsoft.AspNetCore.Mvc;
using DmsBackend.Models;
using System;

namespace DmsBackend.Controllers
{
    [ApiController]
    [Route("thirdparty")]
    public class DummyApiController : ControllerBase
    {
        [HttpPost("dukcapil/check")]
        public IActionResult CheckDukcapil([FromBody] Lead lead)
        {
            if (lead.Nik.StartsWith("111"))
                return Ok(new { refNo = Guid.NewGuid(), status = "match", stopper = false, message = "Data cocok" });
            if (lead.Nik.StartsWith("999"))
                return Ok(new { refNo = Guid.NewGuid(), status = "not_match", stopper = true, message = "Data tidak cocok" });
            if (lead.Nik.StartsWith("000"))
                return BadRequest(new { message = "Error pada NIK" });

            return Ok(new { refNo = Guid.NewGuid(), status = "not_match", stopper = false, message = "Default response" });
        }

        [HttpPost("slik/check")]
        public IActionResult CheckSlik([FromBody] Lead lead)
        {
            bool contains5 = lead.Nik.Contains("5");
            int kolektibilitas = 3;
            bool stopper = false;

            if (contains5)
            {
                kolektibilitas = 5;
                stopper = true;
            }
            else if (int.TryParse(lead.Nik.Substring(lead.Nik.Length - 1), out int lastDigit))
            {
                if (lastDigit % 2 == 0)
                    kolektibilitas = 2;
                else
                    kolektibilitas = 3;
            }

            return Ok(new { kolektibilitas, stopper });
        }
    }
}
