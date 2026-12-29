// Deploy with JWT verification enabled. Set OPENAI_API_KEY as a function secret.
Deno.serve(async req => {
 const reply=(error:string,status:number)=>Response.json({error},{status})
 if(req.method!=='POST')return reply('POST required',405)
 const auth=req.headers.get('Authorization')
 if(!auth)return reply('Sign in',401)
 const check=await fetch(Deno.env.get('SUPABASE_URL')+'/auth/v1/user',{headers:{Authorization:auth,apikey:Deno.env.get('SUPABASE_ANON_KEY')!}})
 if(!check.ok)return reply('Sign in',401)
 const key=Deno.env.get('OPENAI_API_KEY')
 if(!key)return reply('AI unavailable',503)
 const body=await req.json().catch(()=>null)
 const data=body?.profile
 const market=body?.market??null
 if(market && (!Number.isFinite(market.level)||market.level<=0||!Number.isFinite(market.change)||Math.abs(market.change)>100||typeof market.time!=="string"||!/^\d{2}-[A-Za-z]{3}-\d{4} \d{2}:\d{2}$/.test(market.time)))return reply("Invalid snapshot",400)
 const nifty50=market?{level:market.level,percentChange:market.change,asOfIST:market.time}:null
 if(!Array.isArray(data)||data.length!==9||!data.slice(0,8).every((x:unknown)=>typeof x==='number'&&Number.isSafeInteger(x)&&x>=0&&x<=999999999)||!['Low','Moderate','High'].includes(data[8])||!data[6]||data[6]>600||data[7]>24)return reply('Invalid inputs',400)
 const [income,expenses,emi,reserve,target,saved,months,buffer,risk]=data
 const free=income-expenses-emi
 const required=Math.ceil((Math.max(0,(expenses+emi)*buffer-reserve)+Math.max(0,target-saved))/months)
 const result=await fetch('https://api.openai.com/v1/responses',{method:'POST',headers:{Authorization:'Bearer '+key,'Content-Type':'application/json'},body:JSON.stringify({
 model:Deno.env.get('OPENAI_MODEL')||'gpt-5-mini',
 instructions:'Explain the best fit among liquid savings, bank RD or FD and a broad index fund for this Indian INR goal in 180 words. Explain free monthly surplus and required monthly savings including reserve using no growth. Prioritize deficits, emergency gap and costly debt. Compare two choices with liquidity, fees, taxes, risk and deadline. Avoid equity dependence for low risk or under 60 months. If nifty50 is supplied quote timestamp, level and daily move as a possibly delayed user-provided NSE snapshot. Explain its relevance without market timing. Otherwise state market unavailable. Do not invent rates, products, sources, forecasts or guarantees. Mention missing information. Educational only.',
 input:JSON.stringify({income,expenses,emi,reserve,target,saved,months,buffer,risk,free,required,nifty50}),max_output_tokens:1500,store:false})})
 if(!result.ok)return reply('AI unavailable',502)
 const json=await result.json()
 const text=json.output?.find((x:{type:string})=>x.type==='message')?.content?.find((c:{type:string})=>c.type==='output_text')?.text
 return text?Response.json({text}):reply('No answer',502)
})

