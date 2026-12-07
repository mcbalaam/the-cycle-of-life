import {
  for_each = {
    "7tv.mcblm.xyz"    = "fee0aeea8c8aacf6b750ab53d9cab146"
    "cr.mcblm.xyz"     = "d3ce84b47b72f233fe59c0671fe62fb4"
    "immich.mcblm.xyz" = "6e13e577ccf3033c8ded941d4259f0ad"
    "mcblm.xyz"        = "8821f2fa59e959345f027632a8485144"
    "mis.mcblm.xyz"    = "93430b06e66772add2e8f8ab8afba187"
    "net.mcblm.xyz"    = "a0102702dbc3d76271f11f92a2adf3fb"
    "ntfy.mcblm.xyz"   = "b7723b78592ae4ac86ccb1b4becc4f97"
    "omp.mcblm.xyz"    = "99008d358906530efc2dafa833594911"
    "rss.mcblm.xyz"    = "5e9f8ea679a6ec237c539b27abea48d7"
    "vault.mcblm.xyz"  = "d73f1584294a6ee1bda8f4413aa6905d"
  }

  to = module.cloudflare.cloudflare_dns_record.a[each.key]
  id = "7d1a9371ca975e875322932f8f37c193/${each.value}"
}
