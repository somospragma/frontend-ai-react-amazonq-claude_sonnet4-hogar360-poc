interface IconProps {
  name: string;
  size?: number;
  className?: string;
}

// Import all SVG icons
import arrowRightIcon from '../../../assets/images/arrow-right-icon.svg';
import categoriesIcon from '../../../assets/images/categories-icon.svg';
import dashboardIcon from '../../../assets/images/dashboard-icon.svg';
import editIcon from '../../../assets/images/edit-icon.svg';
import editIcon2 from '../../../assets/images/edit-icon-2.svg';
import propertiesIcon from '../../../assets/images/properties-icon.svg';
import settingsIcon from '../../../assets/images/settings-icon.svg';
import usersIcon from '../../../assets/images/users-icon.svg';

const iconMap: Record<string, string> = {
  'arrow-right-icon': arrowRightIcon,
  'categories-icon': categoriesIcon,
  'dashboard-icon': dashboardIcon,
  'edit-icon': editIcon,
  'edit-icon-2': editIcon2,
  'properties-icon': propertiesIcon,
  'settings-icon': settingsIcon,
  'users-icon': usersIcon,
};

export const Icon = ({ name, size = 24, className = '' }: IconProps) => {
  const iconSrc = iconMap[name];
  
  if (!iconSrc) {
    console.warn(`Icon "${name}" not found`);
    return null;
  }

  return (
    <img
      src={iconSrc}
      alt={name}
      width={size}
      height={size}
      className={className}
    />
  );
};