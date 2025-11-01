--!strict
local HttpService = game:GetService('HttpService')

export type HttpHeader = { [string]: string }

export type HttpResponse = {
	Success: boolean,
	StatusCode: number,
	Body: string,
}

export type DiscordField = {
	name: string?,
	value: string?,
	inline: boolean?,
}

export type DiscordFooter = {
	text: string?,
	icon_url: string?,
}

export type DiscordImage = {
	url: string?,
}

export type DiscordAuthor = {
	name: string?,
	url: string?,
	icon_url: string?,
}

export type DiscordEmbed = {
	title: string?,
	description: string?,
	url: string?,
	color: number?,
	timestamp: string?,
	footer: DiscordFooter?,
	image: DiscordImage?,
	thumbnail: DiscordImage?,
	author: DiscordAuthor?,
	fields: {DiscordField}?,
}

export type DiscordWebhook = {
	content: string?,
	username: string?,
	avatar_url: string?,
	tts: boolean?,
	embeds: {DiscordEmbed}?,
}

export type HttpSystem = {
	_baseUrl: string?,
	Get: (self: HttpSystem, endpoint: string, header: HttpHeader?) -> {}?,
	Post: (self: HttpSystem, endpoint: string, data: {}?, header: HttpHeader?) -> (),
	Patch: (self: HttpSystem, endpoint: string, data: {}?, header: HttpHeader?) -> (),
	SendWebhook: (self: HttpSystem, webhookUrl: string, data: DiscordWebhook) -> boolean,
}

local HttpSystem = {}
HttpSystem.__index = HttpSystem

function HttpSystem.new(baseUrl: string?): HttpSystem
	local self = setmetatable({}, HttpSystem)
	self._baseUrl = baseUrl
	return self:: HttpSystem
end

function HttpSystem:Encode(data: any): string
	local ok, result = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if ok then return result else
		warn(`[HttpSystem] JSON Encode failed: {result}`)
		return '{}'
	end
end

function HttpSystem:Decode(str: string)
	local ok, result = pcall(function()
		return HttpService:JSONDecode(str)
	end)
	if ok then return result else
		warn(`[HttpSystem] JSON Decode failed: {result}`)
		return nil
	end
end

function HttpSystem:Get(endpoint: string, header: HttpHeader?): {}?
	if not self._baseUrl then return nil end
	local url = self._baseUrl:: string .. endpoint
	local ok, result = pcall(function()
		return HttpService:GetAsync(url, true, header or {})
	end)
	if ok then return self:Decode(result) else
		warn(`[HttpSystem] GET failed: {result}`)
		return nil
	end
end

function HttpSystem:Post(endpoint: string, data: {}?, header: HttpHeader?)
	if not self._baseUrl then return end
	local url = self._baseUrl:: string .. endpoint
	local body = self:Encode(data or {})
	local ok, result = pcall(function()
		return HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson, false, header or {})
	end)
	if not ok then
		warn(`[HttpSystem] POST failed: {result}`)
	end
end

function HttpSystem:Patch(endpoint: string, data: {}?, header: HttpHeader?)
	if not self._baseUrl then return end
	local url = self._baseUrl:: string .. endpoint
	local body = self:Encode(data or {})
	local ok, response = pcall(function()
		return HttpService:RequestAsync({
			Url = url,
			Method = "PATCH",
			Headers = header or {["Content-Type"] = "application/json"},
			Body = body
		})
	end)
	if not ok or not response.Success then
		warn(`[HttpSystem] PATCH failed: {response and response.StatusMessage}`)
	end
end

function HttpSystem:SendWebhook(webhookUrl: string, data: DiscordWebhook): boolean
	data.content = data.content or ''
	data.embeds = data.embeds or {}
	local ok, response = pcall(function()
		return HttpService:PostAsync(
			webhookUrl,
			self:Encode(data),
			Enum.HttpContentType.ApplicationJson
		)
	end)
	if not ok then
		warn(`[HttpSystem] Webhook failed: {response}`)
		return false
	end
	return true
end

return HttpSystem
