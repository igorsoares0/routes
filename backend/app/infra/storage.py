"""Armazenamento de fotos de comprovante (doc §19, §21), compatível com S3.

Produção: Cloudflare R2. Local: MinIO no docker compose. Mesmo código, muda só o endereço.
- O app envia a foto direto ao armazenamento por URL pré-assinada (a API nunca recebe o arquivo).
- Bucket privado; URLs com validade curta.
"""

import asyncio
import logging
from functools import cached_property

import boto3
from botocore.client import Config
from botocore.exceptions import BotoCoreError, ClientError

from app.config import Settings

log = logging.getLogger("rotas.storage")


class PhotoStorage:
    def __init__(self, cfg: Settings) -> None:
        self._cfg = cfg
        self._bucket_ready = False

    @cached_property
    def _s3(self):  # type: ignore[no-untyped-def]
        return boto3.client(
            "s3",
            endpoint_url=self._cfg.storage_endpoint,
            aws_access_key_id=self._cfg.storage_access_key,
            aws_secret_access_key=self._cfg.storage_secret_key,
            region_name=self._cfg.storage_region,
            config=Config(signature_version="s3v4", s3={"addressing_style": "path"}),
        )

    async def ensure_bucket(self) -> None:
        """Cria o bucket local na primeira vez (no R2 ele é criado no painel)."""
        if self._bucket_ready:
            return

        def _ensure() -> None:
            try:
                self._s3.head_bucket(Bucket=self._cfg.storage_bucket)
            except ClientError:
                self._s3.create_bucket(Bucket=self._cfg.storage_bucket)

        await asyncio.to_thread(_ensure)
        self._bucket_ready = True

    async def upload_url(self, key: str, content_type: str = "image/webp") -> str:
        await self.ensure_bucket()
        return await asyncio.to_thread(
            self._s3.generate_presigned_url,
            "put_object",
            Params={"Bucket": self._cfg.storage_bucket, "Key": key, "ContentType": content_type},
            ExpiresIn=self._cfg.photo_url_ttl_s,
        )

    async def view_url(self, key: str) -> str:
        return await asyncio.to_thread(
            self._s3.generate_presigned_url,
            "get_object",
            Params={"Bucket": self._cfg.storage_bucket, "Key": key},
            ExpiresIn=self._cfg.photo_url_ttl_s,
        )

    async def exists(self, key: str) -> bool:
        def _head() -> bool:
            try:
                self._s3.head_object(Bucket=self._cfg.storage_bucket, Key=key)
                return True
            except ClientError:
                return False

        return await asyncio.to_thread(_head)

    async def delete_prefix(self, prefix: str) -> int:
        """Apaga todas as fotos de um prefixo (ex.: uma rota). Devolve quantas apagou."""

        def _delete() -> int:
            deleted = 0
            pages = self._s3.get_paginator("list_objects_v2").paginate(
                Bucket=self._cfg.storage_bucket, Prefix=prefix
            )
            for page in pages:
                keys = [{"Key": o["Key"]} for o in page.get("Contents", [])]
                if keys:
                    self._s3.delete_objects(
                        Bucket=self._cfg.storage_bucket, Delete={"Objects": keys}
                    )
                    deleted += len(keys)
            return deleted

        try:
            return await asyncio.to_thread(_delete)
        except (BotoCoreError, ClientError) as exc:
            log.warning("falha ao apagar fotos (%s): %s", prefix, type(exc).__name__)
            return 0
