{ inputs, moduleWithSystem, ... }:
{
	flake.nixosModules.docker = moduleWithSystem ({ self', ... }: { config, ... }:
	{
		virtualisation.docker = {
			enable = true;
		};

		virtualisation.virtualbox.host= {
			enable = true;
			enableExtensionPack = true;
		};

		users.extraGroups.vboxusers.members = [ "thomas" ];
		users.users.thomas.extraGroups = [ "docker" ];

		boot.kernelModules = [ "vboxdrv" "vboxnetadp" "vboxnetflt" ];
		boot.extraModulePackages = [ kernelModules ];

	});
}
